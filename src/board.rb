require 'ruby2d'
require_relative 'tile'
require_relative 'piece'
require_relative 'renderer'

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

  attr_reader :grid

  def initialize(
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
        Renderer.label_rows_and_cols(row: i, col: j, tile_size:)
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

  private

  attr_reader :width, :height
end
