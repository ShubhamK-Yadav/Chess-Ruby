class Renderer
  ROWS = 8
  COLS = 8
  X_POS = 100
  Y_POS = 100

  NUMBER_LABEL_X_OFFSET = 2
  NUMBER_LABEL_Y_OFFSET = 5
  LETTER_LABEL_X_OFFSET = 10
  LETTER_LABEL_Y_OFFSET = 16

  LABEL_SIZE = 12
  LABEL_Z = 5

  class << self
    attr_accessor :overlay_tiles, :check_tile

    def label_rows_and_cols(row:, col:, tile_size:)
      numerical_val = (ROWS - row).to_s
      alphabetical_val = ('a'.ord + col).chr
      x = (col * tile_size) + X_POS
      y = (row * tile_size) + Y_POS
      color = (row + col).odd? ? 'white' : 'black'

      if col.zero?
        draw_label(
          numerical_val,
          x: x + NUMBER_LABEL_X_OFFSET,
          y: y + NUMBER_LABEL_Y_OFFSET,
          color:
        )
      end

      if row == 7
        draw_label(
          alphabetical_val,
          x: x + tile_size - LETTER_LABEL_X_OFFSET,
          y: y + tile_size - LETTER_LABEL_Y_OFFSET,
          color:
        )
      end
    end

    def draw_label(text, x:, y:, color:)
      Text.new(
        text,
        x:,
        y:,
        color:,
        z: LABEL_Z,
        size: LABEL_SIZE
      )
    end

    def highlight_valid_moves(tiles:)
      return if tiles.nil?

      self.overlay_tiles = tiles.map do |tile|
        Square.new(
          x: tile.x,
          y: tile.y,
          size: tile.size,
          color: 'green',
          opacity: 0.6,
          z: 15
        )
      end
    end

    def clear_highlights
      overlay_tiles&.each(&:remove)
      self.overlay_tiles = []
    end

    def show_king_check(tile:)
      return if tile.nil?

      self.check_tile = Square.new(
        x: tile.x,
        y: tile.y,
        size: tile.size,
        color: 'red',
        opacity: 0.6,
        z: 15
      )
    end

    def clear_king_check
      check_tile&.remove
      self.check_tile = nil
    end
  end
end
