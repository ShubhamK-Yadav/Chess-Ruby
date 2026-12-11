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

  HUD_WIDTH = 125
  HUD_HEIGHT = 50
  HUD_BORDER_STROKE = 'green'.freeze
  HUD_BORDER_WIDTH = 2
  HUD_ITEM_GAP = 5

  HUD_X = 200
  HUD_Y = 200
  HUD_Z = 25

  HUD_PIECE_WIDTH = 25
  HUD_PIECE_HEIGHT = 32

  class << self
    attr_accessor :overlay_tiles, :check_tile, :promotion_images, :promotion_hud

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

    def promotion_options
      [Rook, Knight, Bishop, Queen]
    end

    def option_at(x:, y:, promotion: nil)
      return if promotion.nil?
      return if promotion_images == []

      hud_x = promotion[:hud_x]
      hud_y = promotion[:hud_y]
      selected_option = nil

      promotion_options.each_with_index.find do |_option, i|
        option_x = hud_x + HUD_ITEM_GAP + (i * (HUD_PIECE_WIDTH + HUD_ITEM_GAP))
        option_y = hud_y + (HUD_PIECE_HEIGHT - (HUD_HEIGHT / 2))
        selected_option = promotion_options[i] if x.between?(option_x, option_x + HUD_PIECE_WIDTH) && y.between?(hud_y, option_y + HUD_PIECE_HEIGHT)
      end
      selected_option
    end

    def promote_to(piece_class:, tile:, color:)
      return unless tile && piece_class && color

      remove_piece(tile:)
      add_piece(tile:, piece_class:, color:)
    end

    def pawn_promoted?(tile:)
      tile.piece != instance_of?(Pawn)
    end

    def add_piece(tile:, piece_class:, color:)
      piece = piece_class.new(
        name: piece_class,
        tile_x: tile.x,
        tile_y: tile.y,
        color:
      )

      tile.piece = piece
    end

    def remove_piece(tile:)
      tile.piece&.sprite&.remove
      tile.piece = nil
    end

    def clear_hud
      clear_promotion_images
      clear_hud_rects
    end

    def clear_hud_rects
      promotion_hud&.each(&:remove)
      self.promotion_hud = nil
    end

    def clear_promotion_images
      promotion_images&.each(&:remove)
      self.promotion_images = []
    end

    def show_promotion_option(color:, x:, y:)
      self.promotion_images = []
      # for each promotion_options, find their sprite and render small readable version on the hud
      promotion_options.each_with_index do |piece_option, i|
        image_path = "../assets/#{color}_#{piece_option.to_s.downcase}.png"

        promotion_images.append(
          Image.new(
            image_path,
            x: x + HUD_ITEM_GAP + (i * (HUD_PIECE_WIDTH + HUD_ITEM_GAP)),
            y: y + (HUD_PIECE_HEIGHT - (HUD_HEIGHT / 2)),
            z: HUD_Z + 10,
            width: HUD_PIECE_WIDTH,
            height: HUD_PIECE_HEIGHT
          )
        )
      end
    end

    def render_promotion_hud(hud_x:, hud_y:)
      self.promotion_hud = render_rect(
        x: hud_x,
        y: hud_y,
        width: HUD_WIDTH,
        height: HUD_HEIGHT,
        z: HUD_Z,
        color: 'white'
      )
    end

    def render_rect(x:, y:, width:, height:, z:, color: 'gray')
      [
        render_border(x:, y:, width:, height:, z:),
        render_inner_shape(x:, y:, width:, height:, z: z + 1, color:)
      ]
    end

    def render_border(x:, y:, width:, height:, z:)
      Rectangle.new(x:, y:, width:, height:, z:, color: HUD_BORDER_STROKE)
    end

    def render_inner_shape(x:, y:, width:, height:, z:, color:)
      Rectangle.new(
        x: x + HUD_BORDER_WIDTH,
        y: y + HUD_BORDER_WIDTH,
        width: width - (HUD_BORDER_WIDTH * 2),
        height: height - (HUD_BORDER_WIDTH * 2),
        z:,
        color:
      )
    end
  end
end
