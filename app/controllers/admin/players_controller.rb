class Admin::PlayersController < ApplicationController
  before_action :require_admin!
  before_action :set_player, only: %i[block unblock]
  def index
    @reset_at = Setting.current.leaderboard_reset_at

    points_sum =
      if @reset_at
        Player.sanitize_sql_array(
          [
            "SUM(CASE WHEN games.finished_at >= ? THEN games.points ELSE 0 END)",
            @reset_at
          ]
        )
      else
        "SUM(games.points)"
      end

    players = Player.left_joins(:games)
                .select("players.*", "COALESCE(#{points_sum}, 0) AS total_points")
                .group("players.id")
                .order(Arel.sql("#{points_sum} DESC"), :name)

    @pagy, @players = pagy(:offset, players, limit: 15)
 end
 def block
  update_block_status(true, "Jugador bloqueado.")
 end

  def unblock
    update_block_status(false, "Jugador desbloqueado.")
  end

  def reset
    if Setting.current.update(leaderboard_reset_at: Time.current)
      redirect_to admin_players_path, notice: "Tabla reiniciada."
    else
      redirect_to admin_players_path, alert: "No se pudo reiniciar la tabla."
    end
  end

  private

  def set_player
    @player = Player.find(params[:id])
  end

  def update_block_status(blocked, notice)
    if @player.update(blocked: blocked)
      redirect_to admin_players_path, notice: notice
    else
      redirect_to admin_players_path, alert: "No se pudo actualizar el estado del jugador."
    end
  end
end
