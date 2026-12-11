# Chess rules. Holds no state: everything it needs is passed in.
module Rules
  module_function

  def legal_moves(board:, from:)
    moves = from.piece.find_moves(board_state: board.grid, current_tile: from)
    moves.reject do |to|
      to.piece.instance_of?(King) || exposes_king?(board:, from:, to:)
    end
  end

  def king_tile(board:, color:)
    board.tiles.find { |tile| tile.piece.instance_of?(King) && tile.piece.color == color }
  end

  def in_check?(board:, color:)
    target = king_tile(board:, color:)

    board.tiles.any? do |tile|
      next false if tile.piece.nil? || tile.piece.color == color

      attacks(board:, from: tile).include?(target)
    end
  end

  def attacks(board:, from:)
    if from.piece.instance_of?(Pawn)
      from.piece.diag_moves_for_check(board_state: board.grid, current_tile: from)
    else
      from.piece.find_moves(board_state: board.grid, current_tile: from, attack: true)
    end
  end

  # Tries the move, looks for check, then always puts the pieces back.
  def exposes_king?(board:, from:, to:)
    mover = from.piece
    captured = to.piece
    to.piece = mover
    from.piece = nil
    in_check?(board:, color: mover.color)
  ensure
    from.piece = mover
    to.piece = captured
  end
end
