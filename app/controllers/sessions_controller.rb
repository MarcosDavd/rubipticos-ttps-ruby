class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[ new create ]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_session_path, alert: "Demasiados intentos. Intenta nuevamente mas tarde" }

  def new
  end

def create
  user = User.authenticate_by(params.permit(:email, :password))

  if user.nil?
    flash.now[:alert] = "Email o contraseña incorrectos."
    render :new, status: :unprocessable_entity
  elsif !user.active?
    flash.now[:alert] = "Tu cuenta se encuentra desactivada. Contactá a un administrador."
    render :new, status: :unprocessable_entity
  else
    start_new_session_for user
    redirect_to after_authentication_url
  end
end

  def destroy
    terminate_session
    redirect_to new_session_path, status: :see_other
  end
end
