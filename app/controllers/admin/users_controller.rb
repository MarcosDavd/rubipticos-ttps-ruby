module Admin
  class UsersController < ApplicationController
    before_action :require_admin!
    before_action :set_user, only: %i[edit update activate deactivate]

    def index
      @pagy, @users = pagy(:offset, User.order(:email), limit: 15)
    end

    def new
      @user = User.new
    end

    def create
      @user = User.new(user_params)

      if @user.save
        redirect_to admin_users_path, notice: "Usuario creado correctamente."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

def update
  if demoting_last_active_admin?
    @user.errors.add(:role, "No podes sacar al último administrador activo.")
    render :edit, status: :unprocessable_entity
    return
  end
  if self_demoting?
    @user.errors.add(:role, "No podes reducir tu propio rol.")
    render :edit, status: :unprocessable_entity
    return
  end

  @user.assign_attributes(user_params)

  unless @user.has_changes_to_save?
    redirect_to admin_users_path, notice: "No se realizaron cambios."
    return
  end

  if @user.save
    redirect_to admin_users_path, notice: "Usuario actualizado correctamente."
  else
    render :edit, status: :unprocessable_entity
  end
end

    def deactivate
      if last_active_admin?
        redirect_to admin_users_path, alert: "No podes desactivar al último administrador activo."
      elsif @user == Current.user
        redirect_to admin_users_path, alert: "No podes desactivar tu propia cuenta."
      elsif @user.update(active: false)
        redirect_to admin_users_path, notice: "Usuario desactivado correctamente."
      else
        redirect_to admin_users_path, alert: "No se pudo desactivar el usuario."
      end
    end

    def activate
      if @user.update(active: true)
        redirect_to admin_users_path, notice: "Usuario activado correctamente."
      else
        redirect_to admin_users_path, alert: "No se pudo activar el usuario."
      end
    end

    private
      def set_user
        @user = User.find(params[:id])
      end

      def user_params
        params.require(:user).permit(:email, :password, :password_confirmation, :role)
      end

      def last_active_admin?
        @user.admin? &&
        @user.active? &&
        User.admin.where(active: true).count == 1
      end
      def demoting_last_active_admin?
        last_active_admin? &&
        user_params[:role].present? &&
        user_params[:role] != "admin"
      end
      def self_demoting?
        @user == Current.user && user_params[:role].present? && user_params[:role] != "admin"
      end
  end
end
