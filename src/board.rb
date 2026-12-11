require 'ruby2d'
require_relative 'tile'
require_relative 'piece'
require_relative 'renderer'

# Owns the tiles and where the pieces are.
class Board
  ROWS = 8
  COLS = 8
  X_POS = 100
  Y_POS = 100
  WIDTH = 600
  HEIGHT = 600

  attr_reader :grid

  def initialize(width: WIDTH, height: HEIGHT)
    @width = width
    @height = height
  end

  def tile_size
    width / COLS
  end

  def create_board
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

  def tiles
    grid.flatten
  end

  def tile_at(x:, y:)
    tiles.find do |tile|
      x.between?(tile.x, tile.x + tile_size) && y.between?(tile.y, tile.y + tile_size)
    end
  end

  def place(piece, on:)
    on.piece&.sprite&.remove
    on.piece = piece
  end

  def move(from:, to:)
    place(from.piece, on: to)
    from.piece = nil
  end

  private

  attr_reader :width
end
