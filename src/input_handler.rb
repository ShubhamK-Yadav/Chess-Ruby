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
    tile = SharedGameLogic.tile_at(x:, y:, board:)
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
    target_tile = SharedGameLogic.tile_at(x:, y:, board:) || origin_tile

    if SharedGameLogic.target_tile_valid?(origin_tile:, target_tile:, valid_move_tiles:)
      move_piece(to: target_tile)
      promote_pawn(current_piece: dragging_piece, tile: target_tile) if dragging_piece.instance_of?(Pawn)
      end_turn
    else
      reset_sprite
    end

    self.dragging_piece = nil
    self.origin_tile = nil
  end

  def promote_pawn(current_piece:, tile:)
    hud_x = current_piece.x - 40
    hud_y = current_piece.y - 50
    Renderer.render_promotion_hud(hud_x:, hud_y:) if pawn_promotion?(current_piece:, tile:)
  end

  def pawn_promotion?(current_piece:, tile:)
    current_piece.instance_of?(Pawn) && current_piece.promotion?(current_tile: tile)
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
end
