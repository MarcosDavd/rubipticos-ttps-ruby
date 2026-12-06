class CrypticSyncController < ApplicationController
  before_action -> { require_admin!(message: "Acceso restringido a administradores.") }

  def index
    @settings = Setting.current
    load_synchronization_index
  end

  def update_settings
    @settings = Setting.current

    if @settings.update(settings_params)
      redirect_to admin_synchronizations_path, notice: "URL del catálogo actualizada."
    else
      load_synchronization_index
      render :index, status: :unprocessable_entity
    end
  end

  def show
    @synchronization = Synchronization.find(params[:id])
  end

  def create
    @synchronization = CrypticSync::CrypticSyncService.new(user: Current.user).call

    case @synchronization.status
    when "success"
      redirect_to admin_synchronization_path(@synchronization), notice: "Sincronización completada con éxito."
    when "unchanged"
      redirect_to admin_synchronization_path(@synchronization), notice: "No se encontraron cambios en el catálogo."
    when "failed"
      redirect_to admin_synchronization_path(@synchronization), alert: "La sincronización falló. Por favor, revisa los registros para más detalles."
    when "deprecated"
      redirect_to admin_synchronizations_path, alert: "El catálogo configurado no contiene la versión vigente."
    end
  end

  private

  def load_synchronization_index
    @synchronizations = Synchronization.order(created_at: :desc).limit(30)
    @last_sync = @synchronizations.first
  end

  def settings_params
    params.require(:setting).permit(:source_url)
  end
end
