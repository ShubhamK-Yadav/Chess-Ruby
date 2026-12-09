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

  attr_accessor :check_tile, :origin_tile, :target_tile, :dragging_piece,
                :valid_move_tiles, :overlay_tiles, :player_turn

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

  def start_drag(x:, y:)
    tile = tile_at(x:, y:)
    return unless tile

    self.origin_tile = tile
    return if origin_tile.piece.nil?

    return unless origin_tile.piece.color == SharedGameLogic.player_turn

    self.dragging_piece = origin_tile.piece
    self.valid_move_tiles = dragging_piece.find_moves(board_state: grid, current_tile: origin_tile)
    SharedGameLogic.find_safe_moves(
      move_tiles: valid_move_tiles,
      from_tile: origin_tile,
      board_state: grid
    )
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

    # change the color of the tile back to original color
    Renderer.clear_highlights

    # find the valid tiles if there is a piece selected
    self.target_tile = tile_at(x:, y:) || origin_tile

    x = target_tile.x + SHIFT_X_BY
    y = target_tile.y + SHIFT_Y_BY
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
      SharedGameLogic.change_player_turn

      if SharedGameLogic.king_in_check?(board_state: grid)
        king_tile = SharedGameLogic.find_king_tile(board_state: grid)
        Renderer.show_king_check(tile: king_tile)
      else
        Renderer.clear_king_check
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
    tile_size = board.tile_size
    grid.flatten.each do |tile|
      return tile if x.between?(tile.x, tile.x + tile_size) && y.between?(tile.y, tile.y + tile_size)
    end
    false
  end
end
