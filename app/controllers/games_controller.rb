class GamesController < ApplicationController
  before_action :set_current_player
  before_action :set_game, only: %i[show start hint answer surrender]

  # GET  Selección de dificultad ("facil", "medio", "avanzado")
  def new
    @difficulties = Difficulty.order(:id)
  end

  # POST  Asigna un críptico activo no jugado al azar (o retoma partida abierta)
  def create
    difficulty_code = params[:difficulty_code].presence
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
    @share_text = @game.finished? ? WhatsappShareFormatter.format(@game) : nil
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

  private

  # Reemplazar por la obtención del Player desde la cookie firmada / sesión
  # Mientras tanto, toma el primer jugador de prueba si existe para poder navegar la vista
  def set_current_player
    @current_player = Player.first
    unless @current_player
      redirect_to new_game_path, alert: "No hay un jugador activo configurado para probar."
    end
  end

  def set_game
    scope = @current_player ? Game.where(player_id: @current_player.id) : Game.all
    @game = scope.find_by(id: params[:id])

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
