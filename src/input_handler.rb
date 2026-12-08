class Input_Handler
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

  def start_drag(x:, y:)
    tile = tile_at(x:, y:)
    return unless tile

    self.origin_tile = tile
    return if origin_tile.piece.nil?
    return unless origin_tile.piece.color == player_turn

    self.dragging_piece = origin_tile.piece
    valid_move_tiles = dragging_piece.find_moves(board_state: grid, current_tile: origin_tile)

    safe_move_tiles = Set.new
    valid_move_tiles.each do |move_tile|
      king_safety = !exposes_king?(from: origin_tile, to: move_tile)
      safe_move_tiles << move_tile if king_safety
    end

    valid_move_tiles = safe_move_tiles
    if dragging_piece.instance_of?(King)
      valid_move_tiles -= attacked_tiles_by(color: enemy_of(color: dragging_piece.color))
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

end
