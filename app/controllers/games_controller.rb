class GamesController < ApplicationController
  allow_unauthenticated_access
  before_action :require_player
  before_action :set_game, only: %i[show start hint answer surrender]

  # Selección de dificultad ("facil", "medio", "avanzado")
  def new
    @difficulties = Difficulty.order(:id)
  end

  #  Asigna un críptico activo no jugado al azar (o retoma partida abierta)
  def create
    difficulty_code = params[:difficulty_code].presence
    unless Difficulty.exists?(code: difficulty_code)
      redirect_to new_game_path, alert: "Elegí una dificultad válida."
      return
    end

    @game = Game.find_or_assign_for(player: @current_player, difficulty_code: difficulty_code)

    if @game
      redirect_to game_path(@game)
    else
      redirect_to new_game_path, alert: "No hay crípticos disponibles para esa dificultad."
    end
  end

  # GET Muestra la partida, tiempo oficial del servidor, pistas reveladas y resultado
  def show
    @elapsed_seconds = @game.elapsed_seconds
    @remaining_attempts = @game.remaining_attempts
    @revealed_hints = build_revealed_hints(@game)
    @share_text = @game.finished? ? WhatsappShareFormatter.format(@game, play_url: root_url) : nil
  end

  # Al presionar "Jugar", arranca el cronómetro en el servidor
  def start
    if @game.start!
      redirect_to game_path(@game), notice: "¡Partida iniciada! El cronómetro ya está corriendo."
    else
      redirect_to game_path(@game), alert: "No se pudo iniciar la partida."
    end
  end

  # Pide la siguiente pista escalonada (1 a 4) en orden
  def hint
    result = @game.request_hint!

    if result[:ok]
      redirect_to game_path(@game), notice: result[:message]
    else
      redirect_to game_path(@game), alert: result[:message]
    end
  end

  # Envía un intento (hasta 5 en total) validado en el servidor
  def answer
    result = @game.submit_answer!(params[:answer])

    if result[:ok]
      redirect_to game_path(@game), notice: result[:message]
    else
      redirect_to game_path(@game), alert: result[:message]
    end
  end

  # Se rinde: 0 puntos y revela respuesta y explicación
  def surrender
    result = @game.surrender!

    if result[:ok]
      redirect_to game_path(@game), alert: result[:message]
    else
      redirect_to game_path(@game), alert: result[:message]
    end
  end

  def play_now
    @game = Game.find_or_assign_for(player: @current_player)

    if @game
      redirect_to game_path(@game)
    else
      redirect_to new_game_path, alert: "No hay crípticos disponibles para jugar."
    end
  end

  # Asigna o retoma el críptico determinístico del día con daily: true
  def daily
    daily_cryptic = DailyCrypticSelector.select_for(Cryptic.all, date: Date.current)
    return redirect_to(new_game_path, alert: "No hay crípticos del día disponibles.") unless daily_cryptic
    return redirect_to(new_player_path, alert: "Elegí tu nombre para jugar.") unless current_player

    @game = Game.find_by(player_id: current_player.id, cryptic_id: daily_cryptic.id)

    if @game
      if @game.finished? && !@game.daily?
        return redirect_to game_path(@game),
                           alert: "Ya resolviste este críptico en una partida anterior."
      end

      @game.update!(daily: true) unless @game.daily?
    else
      @game = Game.create!(
        player: current_player,
        cryptic: daily_cryptic,
        status: Game::STATUSES[:pending],
        attempts_count: 0,
        hints_used: 0,
        points: 0,
        daily: true
      )
    end

    redirect_to game_path(@game)
  rescue ActiveRecord::RecordInvalid, ActiveRecord::StatementInvalid => e
    Rails.logger.error("[GamesController#daily] Error creando partida diaria: #{e.class} - #{e.message}")
    redirect_to new_game_path, alert: "No se pudo iniciar la partida diaria: #{e.message}"
  end

  private

  def set_game
    @game = @current_player.games.find_by(id: params[:id])

    unless @game
      redirect_to new_game_path, alert: "Partida no encontrada."
    end
  end

  # Reconstruye las pistas ya usadas (1..hints_used) en orden escalonado
  def build_revealed_hints(game)
    return [] if game.hints_used.to_i <= 0

    (1..game.hints_used).map do |step|
      game.send(:build_hint, step)
    end
  end
end
