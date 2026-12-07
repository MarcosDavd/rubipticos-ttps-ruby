class AdminUserProvisioner
  def self.call
    email = admin_email
    password = admin_password

    user = User.find_or_create_by!(email: email) do |record|
      record.password = password
      record.role = :admin
      record.active = true
    end

    user.update!(role: :admin, active: true) unless user.admin? && user.active?
    user
  end

  def self.admin_email
    email = ENV["ADMIN_EMAIL"]
    raise ArgumentError, "Debes definir ADMIN_EMAIL como variable de entorno." if email.blank?

    email
  end
  private_class_method :admin_email

  def self.admin_password
    password = ENV["ADMIN_PASSWORD"]
    raise ArgumentError, "Debes definir ADMIN_PASSWORD como variable de entorno." if password.blank?

    password
  end
  private_class_method :admin_password
end
