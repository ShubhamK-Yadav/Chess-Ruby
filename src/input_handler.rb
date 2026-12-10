require_relative 'shared_game_logic'

class Input_Handler
  SHIFT_X_BY = 10
  SHIFT_Y_BY = 5
  PIECE_WIDTH = 50
  PIECE_HEIGHT = 64

  def initialize(board:)
    @board = board
    @grid = board.grid
    register_events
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

  attr_reader :board, :grid
  attr_accessor :check_tile, :origin_tile, :target_tile, :dragging_piece,
                :valid_move_tiles, :overlay_tiles, :player_turn

  def start_drag(x:, y:)
    tile = tile_at(x:, y:)
    return unless tile

    self.origin_tile = tile
    return if origin_tile.piece.nil?

    return unless origin_tile.piece.color == SharedGameLogic.player_turn

    self.dragging_piece = origin_tile.piece
    self.valid_move_tiles = dragging_piece.find_moves(board_state: grid, current_tile: origin_tile)
    self.valid_move_tiles = SharedGameLogic.find_safe_moves(
      move_tiles: valid_move_tiles,
      from_tile: origin_tile,
      board_state: grid
    )
    Renderer.highlight_valid_moves(tiles: valid_move_tiles)
  end

  def drag(x:, y:)
    return unless dragging_piece

    dragging_piece.move_sprite(
      x: x - PIECE_WIDTH / 2,
      y: y - PIECE_HEIGHT / 2
    )
  end

  def drop(x:, y:)
    return unless dragging_piece

    Renderer.clear_highlights
    target_tile = tile_at(x:, y:) || origin_tile

    if target_tile_valid?(target_tile:)
      move_piece(to: target_tile)
      end_turn
    else
      reset_sprite
    end

    self.dragging_piece = nil
    self.origin_tile = nil
  end

  def move_piece(to:)
    to.piece&.sprite&.remove
    to.piece = dragging_piece
    origin_tile.piece = nil

    dragging_piece.x = to.x + SHIFT_X_BY
    dragging_piece.y = to.y + SHIFT_Y_BY
    dragging_piece.moved = true
    reset_sprite
  end

  # moves the sprite to the piece's stored position
  def reset_sprite
    dragging_piece.move_sprite(x: dragging_piece.x, y: dragging_piece.y)
  end

  def end_turn
    SharedGameLogic.change_player_turn
    update_check_highlight
  end

  def update_check_highlight
    Renderer.clear_king_check
    return unless SharedGameLogic.king_in_check?(board_state: grid)

    Renderer.show_king_check(tile: SharedGameLogic.find_king_tile(board_state: grid))
  end

  # check if the target tile is a valid tile (target tile from a valid move)
  def target_tile_valid?(target_tile:)
    return false if target_tile == origin_tile
    return false if !target_tile.piece.nil? && target_tile.piece.instance_of?(King)

    valid_move_tiles.include?(target_tile)
  end

  def tile_at(x:, y:)
    tile_size = board.tile_size
    grid.flatten.each do |tile|
      return tile if x.between?(tile.x, tile.x + tile_size) && y.between?(tile.y, tile.y + tile_size)
    end
    false
  end
end
