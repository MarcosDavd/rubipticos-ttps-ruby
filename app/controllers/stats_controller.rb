class StatsController < ApplicationController
    before_action :require_admin!

    def index
        # Filtros
        @from = params[:from].presence
        @to = params[:to].presence
        @from = @to = nil unless @from.present? && @to.present?

        @registrations_by_month = StatsService.players_registrations_by_month(@from, @to)
        @registered_players = @registrations_by_month.values.sum
        @top_cryptics = StatsService.most_solved_cryptics(@from, @to)
        @max_cryptic_count = @top_cryptics.map(&:last).max || 0
        @players = Player.order(:name)
        @selected_player = @players.find_by(id: params[:player_id])
        @player_result = StatsService.solved_percentage_for_player(@selected_player, @from, @to)

    end
    private 

    def require_admin!
        unless Current.user&.admin?
        redirect_to root_path, alert: "Acceso restringido a administradores."
        end
    end
end