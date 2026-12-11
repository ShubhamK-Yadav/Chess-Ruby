require 'ruby2d'

# Draws board decorations. Knows nothing about the rules.
class Renderer
  NUMBER_LABEL_X_OFFSET = 2
  NUMBER_LABEL_Y_OFFSET = 5
  LETTER_LABEL_X_OFFSET = 10
  LETTER_LABEL_Y_OFFSET = 16
  LABEL_SIZE = 12
  LABEL_Z = 5
  HIGHLIGHT_Z = 15

  class << self
    def label_rows_and_cols(row:, col:, tile_size:)
      x = (col * tile_size) + Board::X_POS
      y = (row * tile_size) + Board::Y_POS
      color = (row + col).odd? ? 'white' : 'black'

      if col.zero?
        draw_label((Board::ROWS - row).to_s,
                   x: x + NUMBER_LABEL_X_OFFSET, y: y + NUMBER_LABEL_Y_OFFSET, color:)
      end

      return unless row == Board::ROWS - 1

      draw_label(('a'.ord + col).chr,
                 x: x + tile_size - LETTER_LABEL_X_OFFSET,
                 y: y + tile_size - LETTER_LABEL_Y_OFFSET, color:)
    end

    def highlight_valid_moves(tiles:)
      clear_highlights
      @highlights = tiles.map { |tile| overlay(tile, 'green') }
    end

    def clear_highlights
      @highlights&.each(&:remove)
      @highlights = []
    end

    # Pass nil to clear it.
    def show_king_check(tile:)
      @check&.remove
      @check = tile && overlay(tile, 'red')
    end

    private

    def draw_label(text, x:, y:, color:)
      Text.new(text, x:, y:, color:, z: LABEL_Z, size: LABEL_SIZE)
    end

    def overlay(tile, color)
      Square.new(x: tile.x, y: tile.y, size: tile.size, color:, opacity: 0.6, z: HIGHLIGHT_Z)
    end
  end
end
