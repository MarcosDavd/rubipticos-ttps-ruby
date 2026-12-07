
class Game < ApplicationRecord
  MAX_ATTEMPTS = 5
  MAX_HINTS = 4

STATUSES = {
  pending: "pending",         # Juego pendiente, jugada o asignada, aùn no presiono JUGAR
  in_progress: "in progress", # Juego en progreso, reloj corriendo, jugador presionò JUGAR
  won: "won",                 # Juego ganado, acertola respuesta
  lost: "lost",               # Juego perdido, ahhoto os intentos, no acertò la respuesta
  surrendered: "surrendered"  # Juego rendido, se ridiò
}.freeze  # Este diccionario no se puede modificar, es para mostrar en la vista y en el whatsapp share formatter

STATUS_LABELS = {
  STATUSES[:pending] => "Pendiente",
  STATUSES[:in_progress] => "En curso",
  STATUSES[:won] => "Resuelta",
  STATUSES[:lost] => "Perdida",
  STATUSES[:surrendered] => "Rendida"
}.freeze

  belongs_to :player
  belongs_to :cryptic

  validates :status, inclusion: { in: STATUSES.values }
  validates :attempts_count, numericality: { only_integer: true, in: 0..MAX_ATTEMPTS } # solo enteros
  validates :hints_used, numericality: { only_integer: true, in: 0..MAX_HINTS } # solo enteros
  validates :points, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :duration_seconds, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validates :cryptic_id, uniqueness: { scope: :player_id, message: "ya fue asignado a este jugador" }

  # Retoma una partida abierta del jugador (filtrada opcionalmente por código de dificultad)
  # o asigna al azar un críptico activo no jugado
  def self.find_or_assign_for(player:, difficulty_code: nil, daily: false)
    return nil unless player

    open_game = find_open_game(player: player, difficulty_code: difficulty_code)
    return open_game if open_game

    chosen_cryptic = available_cryptics_for(player: player, difficulty_code: difficulty_code).sample
     return nil unless chosen_cryptic


    create!(
      player: player,
      cryptic: chosen_cryptic,
      status: STATUSES[:pending],
      attempts_count: 0,
      hints_used: 0,
      points: 0,
      daily: daily
    )
  end

  # Al presionar "Jugar": arranca el cronómetro en el servidor
  def start!
    return false unless pending?

    update!(
      status: STATUSES[:in_progress], started_at: Time.current)
  end

  # Tiempo oficial en segundos calculado siempre en el servidor
  def elapsed_seconds
    return duration_seconds if finished? && duration_seconds.present?
    return 0 unless started_at

    end_time = finished_at || Time.current
    [ (end_time - started_at).floor, 0 ].max
  end

  def remaining_attempts
    [ MAX_ATTEMPTS - attempts_count, 0 ].max
  end

  # Pide la siguiente pista escalonada (1 a 4), siempre en orden
  def request_hint!
    return { ok: false, message: "La partida no está en curso." } unless in_progress?
    return { ok: false, message: "Ya utilizaste todas las pistas disponibles." } if hints_used >= MAX_HINTS

    next_hint_number = hints_used + 1
    hint_payload = build_hint(next_hint_number)

    update!(hints_used: next_hint_number)

    {
      ok: true,
      hint_number: next_hint_number,
      hint: hint_payload,
      message: "Pista #{next_hint_number} de #{MAX_HINTS} revelada."
    }
  end

  # Valida cada intento en el servidor (hasta 5) sin exponer la respuesta antes de tiempo
  def submit_answer!(submitted_answer)
    return { ok: false, status: status, message: "Esta partida ya finalizó." } unless in_progress?
    return { ok: false, status: status, message: "Ya alcanzaste el máximo de #{MAX_ATTEMPTS} intentos." } if attempts_count >= MAX_ATTEMPTS

    new_attempts = attempts_count + 1

    if AnswerNormalizer.match?(submitted_answer, cryptic.answer)
      now = Time.current
      official_seconds = [ (now - started_at).floor, 0 ].max

      earned_points = calculate_points_hook(duration_seconds: official_seconds)
      self.class.transaction do

        update!(
          attempts_count: new_attempts,
          status: STATUSES[:won],
          finished_at: now,
          duration_seconds: official_seconds,
          points: earned_points
        )
      end

      {
        ok: true,
        status: STATUSES[:won],
        attempts_count: new_attempts,
        duration_seconds: official_seconds,
        points: earned_points,
        explanation: cryptic.explanation,
        message: "¡Respuesta correcta! Resolvió el críptico."
      }
    elsif new_attempts >= MAX_ATTEMPTS
      now = Time.current
      official_seconds = [ (now - started_at).floor, 0 ].max

      update!(
        attempts_count: new_attempts,
        status: STATUSES[:lost],
        finished_at: now,
        duration_seconds: official_seconds,
        points: 0
      )

      {
        ok: false,
        status: STATUSES[:lost],
        attempts_count: new_attempts,
        points: 0,
        answer: cryptic.answer,
        explanation: cryptic.explanation,
        message: "Se agotaron los #{MAX_ATTEMPTS} intentos. ¡Suerte en el próximo críptico!"
      }
    else
      update!(attempts_count: new_attempts)

      {
        ok: false,
        status: STATUSES[:in_progress],
        attempts_count: new_attempts,
        remaining_attempts: MAX_ATTEMPTS - new_attempts,
        message: "Respuesta incorrecta. Te quedan #{MAX_ATTEMPTS - new_attempts} intentos."
      }
    end
  end

  # Rendirse: suma 0 puntos y revela respuesta y explicación
  def surrender!
    return { ok: false, status: status, message: "Esta partida ya finalizó." } unless pending? || in_progress?

    now = Time.current
    official_seconds = started_at ? [ (now - started_at).floor, 0 ].max : 0

    update!(
      status: STATUSES[:surrendered],
      finished_at: now,
      duration_seconds: official_seconds,
      points: 0
    )

    {
      ok: true,
      status: STATUSES[:surrendered],
      points: 0,
      answer: cryptic.answer,
      explanation: cryptic.explanation,
      message: "Te rendiste. Esta partida suma 0 puntos."
    }
  end

  def pending?
    status == STATUSES[:pending]
  end

  def in_progress?
    status == STATUSES[:in_progress]
  end

  def finished?
    [ STATUSES[:won], STATUSES[:lost], STATUSES[:surrendered] ].include?(status)
  end

  def status_label
    STATUS_LABELS.fetch(status, "Desconocido")
  end

  private

  def self.find_open_game(player:, difficulty_code:)
    scope = where(player_id: player.id, status: [ STATUSES[:pending], STATUSES[:in_progress] ])
    if difficulty_code.present?
      scope = scope.joins(cryptic: :difficulty).where(difficulties: { code: difficulty_code })
    end
    scope.order(created_at: :desc).first
  end

  def self.available_cryptics_for(player:, difficulty_code:)
    scope = Cryptic.where(active: true)
    if difficulty_code.present?
      scope = scope.joins(:difficulty).where(difficulties: { code: difficulty_code })
    end

    played_ids = where(player_id: player.id).select(:cryptic_id)
    scope.where.not(id: played_ids)
  end

  # Pistas escalonadas 1..4 según la consigna
  def build_hint(hint_number)
    case hint_number
    when 1
      {
        kind: :type,
        label: "Tipo",
        value: cryptic.cryptic_type&.name
      }
    when 2
      {
        kind: :definition,
        label: "Definición",
        value: cryptic.definitions
      }
    when 3
      {
        kind: :indicators_and_material,
        label: "Indicador y material",
        value: {
          indicators: cryptic.indicators,
          material: cryptic.material
        }
      }
    when 4
      {
        kind: :help,
        label: "Ayuda",
        value: cryptic.hint
      }
    end
  end

  def calculate_points_hook(duration_seconds:)
    self.duration_seconds = duration_seconds
    StreakUpdater.call(player)
    ScoreCalculator.call(self)
  end
end
