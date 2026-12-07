module CurrentPlayer
  extend ActiveSupport::Concern
  COOKIE_NAME= :player_token
  # para que los usen las vistas
  included do
    helper_method :current_player
  end

  private

  def current_player
    return @current_player if defined?(@current_player)
    @current_player=find_player_by_cookie
  end

  def require_player
    player = current_player

    unless player
      session[:return_to_after_player] = request.url if request.get?
      redirect_to new_player_path, alert: "Elegí un nombre para jugar"
      return
    end

    return unless player.blocked?
    end_player_session
    redirect_to new_player_path,
                alert: "Este jugador está bloqueado. Elegí otro nombre."
  end

  def start_player_session(player)
    cookies.signed.permanent[COOKIE_NAME]={
      value: player.token,
      httponly: true,
      same_site: :lax
    }
    @current_player=player
  end

  def end_player_session
    cookies.delete(COOKIE_NAME)
    @current_player=nil
  end

  def after_player_url
    session.delete(:return_to_after_player) || root_path
  end

  def find_player_by_cookie
    token = cookies.signed[COOKIE_NAME]
    return if token.blank?

    player = Player.find_by(token: token)
    cookies.delete(COOKIE_NAME) unless player
    player
  end
end
