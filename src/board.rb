require 'ruby2d'
require_relative 'tile'
require_relative 'piece'

class Board
  ROWS = 8
  COLS = 8
  X_POS = 100
  Y_POS = 100
  WIDTH = 600
  HEIGHT = 600
  SHIFT_X_POS = 10
  SHIFT_Y_POS = 5
  BOARD_Z = 10

  PIECE_WIDTH = 50
  PIECE_HEIGHT = 64
  PIECE_Z = 20

  NUMBER_LABEL_X_OFFSET = 2
  NUMBER_LABEL_Y_OFFSET = 5
  LETTER_LABEL_X_OFFSET = 10
  LETTER_LABEL_Y_OFFSET = 16

  LABEL_SIZE = 12
  LABEL_Z = 5

  attr_reader :grid

  def initialize(
    rows: ROWS,
    cols: COLS,
    width: WIDTH,
    height: HEIGHT
  )
    @width = width
    @height = height
    @player_turn = 'white'
  end

  def tile_size
    width / COLS
  end

  def create_board
    @grid = Array.new(ROWS) { Array.new(COLS) }

    @grid = Array.new(ROWS) do |i|
      Array.new(COLS) do |j|
        label_rows_and_cols(row: i, col: j)
        Tile.new(
          x: (j * tile_size) + X_POS,
          y: (i * tile_size) + Y_POS,
          row: i,
          col: j,
          size: tile_size,
          color: (i + j).even? ? 'white' : 'black'
        )
      end
    end
  end

  def register_events
    Window.on :mouse_down do |event|
      start_drag(x: event.x, y: event.y)
    end

    Window.on :mouse_move do |event|
      drag(x: event.x, y: event.y)
    end

    Window.on :mouse_up do |event|
      drop(x: event.x, y: event.y)
    end
  end

  private

  attr_reader :width, :height
  attr_accessor :check_tile, :origin_tile, :target_tile, :dragging_piece,
                :valid_move_tiles, :overlay_tiles, :player_turn

  def change_player_turn
    self.player_turn = player_turn == 'white' ? 'black' : 'white'
  end

  def label_rows_and_cols(row:, col:)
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

  def start_drag(x:, y:)
    tile = tile_at(x:, y:)
    return unless tile

    self.origin_tile = tile
    return if origin_tile.piece.nil?
    return unless origin_tile.piece.color == player_turn

    self.dragging_piece = origin_tile.piece
    self.valid_move_tiles = dragging_piece.find_moves(board_state: grid, current_tile: origin_tile)

    safe_move_tiles = Set.new
    valid_move_tiles.each do |move_tile|
      king_safety = !exposes_king?(from: origin_tile, to: move_tile)
      safe_move_tiles << move_tile if king_safety
    end

    self.valid_move_tiles = safe_move_tiles
    if dragging_piece.instance_of?(King)
      self.valid_move_tiles -= attacked_tiles_by(color: enemy_of(color: dragging_piece.color))
    end

    highlight_valid_moves(tiles: valid_move_tiles)
  end

  def drag(x:, y:)
    return unless dragging_piece

    dragging_piece.move_sprite(
      x: x - PIECE_WIDTH/2,
      y: y - PIECE_HEIGHT/2
    )
  end

  def drop(x:, y:)
    return unless dragging_piece

    # find the valid tiles if there is a piece selected
    self.target_tile = tile_at(x:, y:) || origin_tile

    x = target_tile.x + SHIFT_X_POS
    y = target_tile.y + SHIFT_Y_POS

    # change the color of the tile back to original color
    clear_highlights

    valid_tile_status = target_tile_valid?(target_tile:)

    if valid_tile_status
      dragging_piece.x = x
      dragging_piece.y = y

      dragging_piece.move_sprite(
        x:,
        y:
      )

      target_tile&.piece&.sprite&.remove
      target_tile.piece = dragging_piece
      dragging_piece.moved = true
      origin_tile.piece = nil
      change_player_turn

      if king_in_check?(color: player_turn)
        tile = find_king_tile(color: player_turn)
        show_king_check(tile:)
      else
        clear_king_check
      end

    elsif !valid_tile_status
      # move sprite back to its original tile
      dragging_piece.move_sprite(
        x: dragging_piece.x,
        y: dragging_piece.y
      )
    end
    self.dragging_piece = nil
    self.origin_tile = nil
  end

  # check if the target tile is a valid tile (target tile from a valid move)
  def target_tile_valid?(target_tile:)
    return false if target_tile == origin_tile
    return false if !target_tile.piece.nil? && target_tile.piece.instance_of?(King)

    valid_move_tiles.include?(target_tile)
  end

  def tile_at(x:, y:)
    grid.flatten.each do |tile|
      return tile if x.between?(tile.x, tile.x+tile_size) && y.between?(tile.y, tile.y+tile_size)
    end
    false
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

  def find_king_tile(color:)
    grid.flatten.each do |tile|
      return tile if tile.piece.instance_of?(King) && tile.piece.color == color
    end
  end

  def attacked_tiles_by(color:)
    attacked_tiles = Set.new

    grid.flatten.each do |tile|
      next if tile.piece.nil?

      curr_piece = tile.piece
      next if curr_piece.color != color

      moves = if curr_piece.instance_of?(Pawn)
                curr_piece.diag_moves_for_check(board_state: grid, current_tile: tile)
              else
                curr_piece.find_moves(board_state: grid, current_tile: tile, attack: true)
              end
      attacked_tiles |= moves
    end
    attacked_tiles
  end

  def enemy_of(color:)
    color == 'white' ? 'black' : 'white'
  end

  def king_in_check?(color:)
    king_tile = find_king_tile(color:)
    attacked_tiles = attacked_tiles_by(color: enemy_of(color:))
    attacked_tiles.include?(king_tile)
  end

  def exposes_king?(from:, to:)
    return if to.nil?

    from_tile_piece = from.piece
    to_tile_piece = to&.piece

    # simulating a move
    to.piece = dragging_piece
    from.piece = nil
    king_safety = king_in_check?(color: player_turn)

    # reverting the move
    from.piece = from_tile_piece
    to.piece = to_tile_piece
    king_safety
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
