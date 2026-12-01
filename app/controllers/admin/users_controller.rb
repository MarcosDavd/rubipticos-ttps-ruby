module Admin
  class UsersController < ApplicationController
    before_action :require_admin!
    before_action :set_user, only: %i[edit update deactivate]

    def index
      @users = User.order(:email)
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
      if self_demoting?
        @user.errors.add(:role, "No podes reducir tu propio rol.")
        render :edit, status: :unprocessable_entity
      elsif @user.update(user_params)
        redirect_to admin_users_path, notice: "Usuario actualizado correctamente."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def deactivate
      if @user == Current.user
        redirect_to admin_users_path, alert: "No podes desactivar tu propia cuenta."
      elsif @user.update(active: false)
        redirect_to admin_users_path, notice: "Usuario desactivado correctamente."
      else
        redirect_to admin_users_path, alert: "No se pudo desactivar el usuario."
      end
    end

    private
      def set_user
        @user = User.find(params[:id])
      end

      def user_params
        params.require(:user).permit(:email, :password, :password_confirmation, :role)
      end

      def self_demoting?
        @user == Current.user && user_params[:role].present? && user_params[:role] != "admin"
      end
  end
end