module Admin
  class CrypticsController < ApplicationController
    before_action :require_admin!
    before_action :set_cryptic, only: %i[statistics activate deactivate]

    def index
      @cryptics = Cryptic.includes(:cryptic_type, :difficulty).order(:source_id)
      @cryptic_types = CrypticType.order(:name)
      @difficulties = Difficulty.order(:name)
      @filter_params = cryptic_filter_params

      if params[:q].present?
        query = "%#{params[:q].to_s.downcase}%"
        @cryptics = @cryptics.where(
          "LOWER(source_id) LIKE :query OR LOWER(clue) LIKE :query OR LOWER(answer) LIKE :query",
          query: query
        )
      end

      if %w[true false].include?(params[:active])
        @cryptics = @cryptics.where(active: params[:active])
      end

      if params[:cryptic_type_id].present?
        @cryptics = @cryptics.where(cryptic_type_id: params[:cryptic_type_id])
      end

      if params[:difficulty_id].present?
        @cryptics = @cryptics.where(difficulty_id: params[:difficulty_id])
      end
      @pagy, @cryptics = pagy(:offset, @cryptics, limit: 15)
    end
    def statistics
      @statistics = StatsService.cryptic_statistics(@cryptic)
    end
    def activate
      update_active_status(true, "Críptico activado.")
    end

    def deactivate
      update_active_status(false, "Críptico desactivado.")
    end

    private

    def set_cryptic
      @cryptic = Cryptic.find(params[:id])
    end
    def cryptic_filter_params
      params.permit(:q, :active, :cryptic_type_id, :difficulty_id, :page).to_h
    end
    def update_active_status(active, notice)
      if @cryptic.update(active: active)
        redirect_to admin_cryptics_path(cryptic_filter_params), notice: notice
      else
        redirect_to admin_cryptics_path(cryptic_filter_params),
            alert: "No se pudo actualizar el estado del críptico."
      end
    end
  end
end
