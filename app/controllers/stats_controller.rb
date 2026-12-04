# class StatsController < ApplicationController
#     before_action :require_admin!

    
#     def index
#     # @stats = CrypticSync::CrypticSyncService.new(user: Current.user).call
#     @statsGameMostPlayed = StatsService.new
#   end

#   def show
#     @stat = Stat.find(params[:id])
#   end

#   def new
#     @stat = Stat.new
#   end

#   private

#   def stat_params
#     params.require(:stat).permit(:name, :value)
#   end
#     private 

#   def require_admin!
#     unless Current.user&.admin?
#       redirect_to root_path, alert: "Acceso restringido a administradores."
#     end
#   end
# end