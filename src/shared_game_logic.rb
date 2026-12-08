class SharedGameLogic
  def change_player_turn
    self.player_turn = player_turn == 'white' ? 'black' : 'white'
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
end
