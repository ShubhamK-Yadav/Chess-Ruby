require_relative 'game'
require_relative 'promotion_menu'
require_relative 'renderer'

# Turns mouse events into game actions, then updates what is on screen.
class Input_Handler
  SHIFT_X_BY = 10
  SHIFT_Y_BY = 5
  PIECE_WIDTH = 50
  PIECE_HEIGHT = 64

  def initialize(board:)
    @board = board
    @game = Game.new(board:)
    register_events
  end

  private

  attr_reader :board, :game

  def register_events
    Window.on(:mouse_down) { |event| press(x: event.x, y: event.y) if event.button == :left }
    Window.on(:mouse_move) { |event| drag(x: event.x, y: event.y) }
    Window.on(:mouse_up) { |event| drop(x: event.x, y: event.y) if event.button == :left }
  end

  def press(x:, y:)
    game.promotion_pending? ? choose_promotion(x:, y:) : start_drag(x:, y:)
  end

  def start_drag(x:, y:)
    tile = board.tile_at(x:, y:)
    return unless tile&.piece&.color == game.turn

    @origin = tile
    @dragged = tile.piece
    Renderer.highlight_valid_moves(tiles: game.legal_moves(from: tile))
  end

  def drag(x:, y:)
    @dragged&.move_sprite(x: x - PIECE_WIDTH / 2, y: y - PIECE_HEIGHT / 2)
  end

  def drop(x:, y:)
    return unless @dragged

    Renderer.clear_highlights
    target = board.tile_at(x:, y:) || @origin
    moved = game.move(from: @origin, to: target)
    snap_sprite(@dragged, moved ? target : @origin)

    if moved
      game.promotion_pending? ? open_promotion_menu(target) : refresh_check
    end
    @dragged = @origin = nil
  end

  def open_promotion_menu(tile)
    @menu = PromotionMenu.new(tile:, color: tile.piece.color, choices: game.promotion_choices)
  end

  # A click that misses every option leaves the menu open.
  def choose_promotion(x:, y:)
    return unless game.promote(@menu.option_at(x:, y:))

    @menu.close
    @menu = nil
    refresh_check
  end

  def snap_sprite(piece, tile)
    piece.x = tile.x + SHIFT_X_BY
    piece.y = tile.y + SHIFT_Y_BY
    piece.move_sprite(x: piece.x, y: piece.y)
  end

  def refresh_check
    Renderer.show_king_check(tile: game.checked_king_tile)
  end
end
