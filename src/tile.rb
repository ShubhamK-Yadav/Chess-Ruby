class Tile
  SIZE = 75
  X_POS = 30
  Y_POS = 30
  Z_VALUE = 2

  def initialize(
    size: SIZE,
    x: X_POS,
    y: Y_POS,
    row: 0,
    col: 0,
    color: 'black',
    piece: nil
  )
    @size = size
    @x = x
    @y = y
    @row = row
    @col = col
    @color = color
    @piece = piece
    create_tile
  end

  attr_accessor :piece
  attr_reader :row, :col, :x, :y, :size, :color

  private

  def create_tile
    Square.new(
      size:,
      x:,
      y:,
      color:,
      z: Z_VALUE
    )
  end
end
