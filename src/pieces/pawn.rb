require_relative '../piece.rb'

class Pawn < Piece
  TOTAL_COLS = 8
  TOTAL_ROWS = 8
  CAPTURE_COL_OFFSET = [-1, 1].freeze

  def find_moves(board_state:, current_tile:)
    valid_move_tiles = Set.new
    current_row = current_tile.row
    current_col = current_tile.col

    # check out of bounds (row 0 and 7)
    if (current_row + row_delta).between?(0, TOTAL_ROWS - 1)
      first_tile = board_state[current_row + row_delta][current_col]
      valid_move_tiles << first_tile if first_tile.piece.nil?

      unless moved
        second_tile = board_state[current_row + (row_delta * 2)][current_col]
        valid_move_tiles << second_tile if second_tile.piece.nil? && first_tile.piece.nil?
      end
    end
    diagonal_capture(board_state:, current_row:, current_col:, valid_move_tiles:)
  end

  def diag_moves_for_check(board_state:, current_tile:)
    current_row = current_tile.row
    current_col = current_tile.col

    diag_move_tiles(board_state:, current_row:, current_col:)
  end

  private

  def row_delta
    color == 'white' ? -1 : 1
  end

  def promotion_row
    color == 'white' ? 0 : 7
  end

  def diag_move_tiles(board_state:, current_row:, current_col:)
    tiles = Set.new
    row = current_row + row_delta

    return tiles unless row.between?(0, TOTAL_ROWS - 1)

    CAPTURE_COL_OFFSET.each do |offset|
      col = current_col + offset
      tiles << board_state[row][col] if col.between?(0, TOTAL_COLS - 1)
    end
    tiles
  end

  def diagonal_capture(board_state:, current_row:, current_col:, valid_move_tiles:)
    diag_tiles = diag_move_tiles(board_state:, current_row:, current_col:)

    diag_tiles.each do |tile|
      valid_move_tiles << tile if !tile.piece.nil? && tile&.piece&.color != color
    end
    valid_move_tiles
  end

  def promotion
    return unless row != promotion_row

    if something
    end
  end
end
