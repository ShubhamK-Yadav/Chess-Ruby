# Chess rules. Holds no state: everything it needs is passed in.
module Rules
  module_function

  CASTLE_KING_STEPS = 2
  ROOK_COLS = [0, 7].freeze

  def legal_moves(board:, from:)
    moves = from.piece.find_moves(board_state: board.grid, current_tile: from)
    moves += castling(board:, from:).to_set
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

  def find_piece(piece_class, board:, color:)
    board.tiles.select { |tile| tile.piece.instance_of?(piece_class) && tile.piece.color == color }
  end

  def castling(board:, from:)
    return [] unless from.piece.instance_of?(King) && !from.piece.moved
    return [] if in_check?(board:, color: from.piece.color)

    # find the rooks and check each side
    rook_tiles = find_piece(Rook, board:, color: from.piece.color)
    rook_tiles = rook_tiles.select { |tile| !tile.piece.moved && tile.row == from.row && ROOK_COLS.include?(tile.col) }
    castle_tiles = rook_tiles.filter_map { |tile| castle_destination(board:, king: from, rook: tile) }
  end

  def castle_destination(board:, king:, rook:)
    direction = rook.col > king.col ? 1 : -1
    curr_col = king.col + direction

    # empty tiles, cols: 1,2,3,5,6
    while curr_col != rook.col
      curr_tile = board.grid[king.row][curr_col]

      return nil unless curr_tile.piece.nil?

      if (curr_tile.col - rook.col).abs <= CASTLE_KING_STEPS && exposes_king?(board:, from: king, to: curr_tile)
        return nil
      end

      curr_col += direction
    end
    board.grid[king.row][king.col + (CASTLE_KING_STEPS * direction)]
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
