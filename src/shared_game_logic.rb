class SharedGameLogic
  @player_turn = 'white'

  class << self
    attr_accessor :player_turn, :promotion

    def change_player_turn
      self.player_turn = player_turn == 'white' ? 'black' : 'white'
    end

    def find_king_tile(board_state:)
      board_state.flatten.each do |tile|
        return tile if tile.piece.instance_of?(King) && tile.piece.color == player_turn
      end
      nil
    end

    def find_safe_moves(move_tiles:, from_tile:, board_state:)
      curr_piece = from_tile.piece
      safe_move_tiles = Set.new

      move_tiles.each do |tile|
        king_safety = !exposes_king?(from: from_tile, to: tile, piece: curr_piece, board_state:)
        safe_move_tiles << tile if king_safety
      end

      move_tiles = safe_move_tiles
      if curr_piece.instance_of?(King)
        move_tiles -= attacked_tiles_by(
          color: enemy_color,
          board_state:
        )
      end
      move_tiles
    end

    def attacked_tiles_by(color:, board_state:)
      attacked_tiles = Set.new

      board_state.flatten.each do |tile|
        next if tile.piece.nil?

        curr_piece = tile.piece
        next if curr_piece.color != color

        moves = if curr_piece.instance_of?(Pawn)
                  curr_piece.diag_moves_for_check(board_state:, current_tile: tile)
                else
                  curr_piece.find_moves(board_state:, current_tile: tile, attack: true)
                end
        attacked_tiles |= moves
      end
      attacked_tiles
    end

    def enemy_color
      player_turn == 'white' ? 'black' : 'white'
    end

    def king_in_check?(board_state:)
      king_tile = find_king_tile(board_state:)
      attacked_tiles = attacked_tiles_by(color: enemy_color, board_state:)
      attacked_tiles.include?(king_tile)
    end

    def exposes_king?(from:, to:, piece:, board_state:)
      return if to.nil?

      from_tile_piece = from.piece
      to_tile_piece = to&.piece

      # simulating a move
      to.piece = piece
      from.piece = nil
      king_safety = king_in_check?(board_state:)

      # reverting the move
      from.piece = from_tile_piece
      to.piece = to_tile_piece
      king_safety
    end

    # check if the target tile is a valid tile (target tile from a valid move)
    def target_tile_valid?(origin_tile:, target_tile:, valid_move_tiles:)
      return false if target_tile == origin_tile
      return false if !target_tile.piece.nil? && target_tile.piece.instance_of?(King)

      valid_move_tiles.include?(target_tile)
    end

    def tile_at(x:, y:, board:)
      tile_size = board.tile_size
      board.grid.flatten.each do |tile|
        return tile if x.between?(tile.x, tile.x + tile_size) && y.between?(tile.y, tile.y + tile_size)
      end
      false
    end

    def promote_pawn(current_piece:, tile:)
      return unless pawn_promotion?(current_piece:, tile:)

      self.promotion = {
        tile:,
        color: current_piece.color,
        hud_x: current_piece.x - 40,
        hud_y: current_piece.y - 50
      }

      Renderer.render_promotion_hud(**promotion.slice(:hud_x, :hud_y))
      Renderer.show_promotion_option(
        color: promotion[:color],
        x: promotion[:hud_x],
        y: promotion[:hud_y]
      )
    end

    def pawn_promotion?(current_piece:, tile:)
      current_piece.promotion?(current_tile: tile)
    end

    def reset_pawn_promotion
      self.promotion = nil
    end
  end
end
