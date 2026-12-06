class PaginasController < ApplicationController
  allow_unauthenticated_access
  def inicio
    @welcome_text=Setting.current.welcome_text
  end

  def como_se_juega
    @cryptic_types= CrypticType.order(:name)
    @difficulties= Difficulty.order(:multiplier)
  end
end
