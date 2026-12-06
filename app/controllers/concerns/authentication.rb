module Authentication
  extend ActiveSupport::Concern

  included do
    before_action :authenticate_user!
    helper_method :authenticated?
  end

  class_methods do
    def allow_unauthenticated_access(**options)
      skip_before_action :authenticate_user!, **options
    end
  end

  private
    def authenticated?
      resume_session
    end

    def authenticate_user!
      resume_session || request_authentication
    end

    def require_admin!(message: "Acceso denegado: no sos administrador.")
      return if Current.user&.admin?

      render "errors/forbidden",
         status: :forbidden,
         locals: { message: message }
    end

    def require_score_editor_or_admin!
      return if Current.user&.score_editor? || Current.user&.admin?

      redirect_to root_path, alert: "No tenes permisos para acceder a esta seccion."
    end

    def resume_session
      Current.session ||= find_session_by_cookie
      return Current.session if Current.user&.active?

      terminate_session if Current.session
      nil
    end

    def find_session_by_cookie
      Session.find_by(id: cookies.signed[:session_id]) if cookies.signed[:session_id]
    end

    def request_authentication
      session[:return_to_after_authenticating] = request.url
      redirect_to new_session_path
    end

    def after_authentication_url
      return admin_cryptics_path if Current.user&.admin?
      return edit_admin_points_path if Current.user&.score_editor?
      session.delete(:return_to_after_authenticating) || home_url
    end

    def start_new_session_for(user)
      user.sessions.create!(user_agent: request.user_agent, ip_address: request.remote_ip).tap do |session|
        Current.session = session
        cookies.signed.permanent[:session_id] = { value: session.id, httponly: true, same_site: :lax }
      end
    end

    def terminate_session
      Current.session.destroy
      Current.session = nil
      cookies.delete(:session_id)
    end
end
