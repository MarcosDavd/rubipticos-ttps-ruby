module Admin
  class PointsController < ApplicationController
    before_action :require_score_editor_or_admin!
    before_action :set_records

    def edit
    end

    def update
      assign_values

      if records.map(&:valid?).all?
        ActiveRecord::Base.transaction { records.each(&:save!) }
        redirect_to edit_admin_points_path, notice: "Puntajes actualizados"
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def set_records
      @cryptic_types = CrypticType.all.sort_by { |type| I18n.transliterate(type.name) }
      @difficulties = Difficulty.order(:multiplier)
    end

    def records
      @cryptic_types + @difficulties
    end

    def assign_values
      @cryptic_types.each do |type|
        value = params.dig(:cryptic_types, type.id.to_s, :points)
        type.points = value unless value.nil?
      end

      @difficulties.each do |difficulty|
        value = params.dig(:difficulties, difficulty.id.to_s, :multiplier)
        difficulty.multiplier = value unless value.nil?
      end
    end
  end
end
