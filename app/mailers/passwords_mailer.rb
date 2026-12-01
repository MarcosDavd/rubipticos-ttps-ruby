class PasswordsMailer < ApplicationMailer
  def reset(user)
    @user = user
    mail subject: "Restablecer contrasena", to: user.email
  end
end
