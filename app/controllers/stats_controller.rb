class StatsController < ApplicationController
    before_action :require_admin!
    
    def index
        @days = (params[:days].presence || 7).to_i
        result = StatsService.most_played_cryptic_with_count(@days)
        @top_cryptic, @top_cryptic_plays = result || [nil, 0]
    end

    private 

    def require_admin!
        unless Current.user&.admin?
        redirect_to root_path, alert: "Acceso restringido a administradores."
        end
    end
end