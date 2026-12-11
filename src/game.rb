require_relative 'rules'

# The state of one game: whose turn it is and whether a promotion is pending.
class Game
  attr_reader :turn

  def initialize(board:)
    @board = board
    @turn = 'white'
    @promotion_tile = nil
  end

  def promotion_choices
    [Rook, Knight, Bishop, Queen]
  end

  def promotion_pending?
    !@promotion_tile.nil?
  end

  def legal_moves(from:)
    return [] if promotion_pending? || from.piece&.color != turn

    Rules.legal_moves(board: @board, from:)
  end

  # Returns true if the move was legal and has been made.
  def move(from:, to:)
    return false unless legal_moves(from:).include?(to)

    piece = from.piece
    @board.move(from:, to:)
    piece.moved = true

    if piece.instance_of?(Pawn) && piece.promotion?(current_tile: to)
      @promotion_tile = to
    else
      end_turn
    end
    true
  end

  def promote(piece_class)
    return false unless promotion_pending? && promotion_choices.include?(piece_class)

    tile = @promotion_tile
    piece = piece_class.new(name: piece_class, tile_x: tile.x, tile_y: tile.y, color: tile.piece.color)
    @board.place(piece, on: tile)
    @promotion_tile = nil
    end_turn
    true
  end

  # The current player's king tile if it is in check, otherwise nil.
  def checked_king_tile
    return unless Rules.in_check?(board: @board, color: turn)

    Rules.king_tile(board: @board, color: turn)
  end

  private

  def end_turn
    @turn = turn == 'white' ? 'black' : 'white'
  end
end
