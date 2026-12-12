require 'ruby2d'

# The popup for choosing a promotion piece. It draws itself, knows what was
# clicked and removes itself.
class PromotionMenu
  WIDTH = 125
  HEIGHT = 50
  BORDER = 2
  GAP = 5
  ITEM_WIDTH = 25
  ITEM_HEIGHT = 32
  ITEM_TOP = 7
  Z = 25

  def initialize(tile:, color:, choices:)
    # keep the menu from hanging off the sides of the board
    x = (tile.x - 30).clamp(Board::X_POS, Board::X_POS + Board::WIDTH - WIDTH)
    y = tile.y - 45

    @background = draw_background(x:, y:)
    @options = choices.each_with_index.map do |choice, i|
      left = x + GAP + (i * (ITEM_WIDTH + GAP))
      [choice, draw_option(choice, color:, x: left, y: y + ITEM_TOP)]
    end
  end

  # The piece class under the click, or nil.
  def option_at(x:, y:)
    choice, _image = @options.find do |_choice, image|
      x.between?(image.x, image.x + image.width) && y.between?(image.y, image.y + image.height)
    end
    choice
  end

  def close
    @background.each(&:remove)
    @options.each { |_choice, image| image.remove }
  end

  private

  def draw_background(x:, y:)
    [
      Rectangle.new(x:, y:, width: WIDTH, height: HEIGHT, z: Z, color: 'green'),
      Rectangle.new(
        x: x + BORDER,
        y: y + BORDER,
        width: WIDTH - (BORDER * 2),
        height: HEIGHT - (BORDER * 2),
        z: Z + 1,
        color: 'white'
      )
    ]
  end

  def draw_option(choice, color:, x:, y:)
    Image.new(
      "../assets/#{color}_#{choice.to_s.downcase}.png",
      x:, y:, z: Z + 2, width: ITEM_WIDTH, height: ITEM_HEIGHT
    )
  end
end
