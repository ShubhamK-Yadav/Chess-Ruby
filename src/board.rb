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

  def initialize(
    width: WIDTH,
    height: HEIGHT
  )
    @width = width
    @height = height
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

  def print_board
    return puts 'Board has not been created yet' unless grid

    separator = "  +#{'---+' * COLS}"

    puts separator
    grid.each_with_index do |row, i|
      cells = row.map { |tile| " #{tile&.piece&.name || ' '} " }
      puts "#{ROWS - i} |#{cells.join('|')}|"
      puts separator
    end
    puts "    #{('a'..'h').first(COLS).join('   ')}"
  end

  attr_reader :grid

  private

  attr_reader :width
end
