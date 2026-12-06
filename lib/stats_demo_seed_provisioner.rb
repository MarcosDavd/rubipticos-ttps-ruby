require "securerandom"

class StatsDemoSeedProvisioner
  USER_MONTHS_AGO = [3, 2, 1, 0].freeze
  PLAYER_NAMES = ["Stats Ana", "Stats Bruno", "Stats Carla", "Stats Diego"].freeze
  EXTRA_CRYPTICS = [
    {
      source_id: "seed-cryptic-004",
      clue: "Estrella y luz del día",
      enumeration: "(3)",
      answer: "SOL",
      definitions: ["Estrella", "luz del día"]
    },
    {
      source_id: "seed-cryptic-005",
      clue: "Masa de agua salada y extensión oceánica",
      enumeration: "(3)",
      answer: "MAR",
      definitions: ["Masa de agua salada", "extensión oceánica"]
    },
    {
      source_id: "seed-cryptic-006",
      clue: "Felino doméstico y herramienta para elevar un auto",
      enumeration: "(4)",
      answer: "GATO",
      definitions: ["Felino doméstico", "herramienta para elevar un auto"]
    },
    {
      source_id: "seed-cryptic-007",
      clue: "Instrumento para abrir y herramienta inglesa",
      enumeration: "(5)",
      answer: "LLAVE",
      definitions: ["Instrumento para abrir", "herramienta inglesa"]
    },
    {
      source_id: "seed-cryptic-008",
      clue: "Mensaje escrito y naipe de la baraja",
      enumeration: "(5)",
      answer: "CARTA",
      definitions: ["Mensaje escrito", "naipe de la baraja"]
    },
    {
      source_id: "seed-cryptic-009",
      clue: "Ser vegetal y nivel de un edificio",
      enumeration: "(6)",
      answer: "PLANTA",
      definitions: ["Ser vegetal", "nivel de un edificio"]
    },
    {
      source_id: "seed-cryptic-010",
      clue: "Ciudad principal y dinero disponible",
      enumeration: "(7)",
      answer: "CAPITAL",
      definitions: ["Ciudad principal", "dinero disponible"]
    }
  ].freeze

  PLAYER_SOLVES = {
    "Stats Ana" => {
      "seed-cryptic-001" => 75,
      "seed-cryptic-002" => 62,
      "seed-cryptic-003" => 50,
      "seed-cryptic-004" => 43,
      "seed-cryptic-005" => 36,
      "seed-cryptic-006" => 29,
      "seed-cryptic-007" => 22,
      "seed-cryptic-008" => 15,
      "seed-cryptic-009" => 8,
      "seed-cryptic-010" => 2
    },
    "Stats Bruno" => {
      "seed-cryptic-001" => 45,
      "seed-cryptic-002" => 35
    },
    "Stats Carla" => {
      "seed-cryptic-001" => 30,
      "seed-cryptic-002" => 20,
      "seed-cryptic-003" => 10
    },
    "Stats Diego" => {
      "seed-cryptic-001" => 5
    }
  }.freeze

  def self.call
    seed_users
    seed_extra_cryptics
    players = seed_players
    seed_solved_games(players)
    seed_in_progress_game(players)
  end

  def self.seed_users
    USER_MONTHS_AGO.each_with_index do |months_ago, index|
      user = User.find_or_initialize_by(email: "stats.demo#{index + 1}@example.test")
      user.password = SecureRandom.hex(32) if user.new_record?
      user.role = :score_editor
      user.active = true
      user.created_at = month_start(months_ago)
      user.save!
    end
  end
  private_class_method :seed_users

  def self.seed_extra_cryptics
    EXTRA_CRYPTICS.each do |attributes|
      cryptic = Cryptic.find_or_initialize_by(source_id: attributes.fetch(:source_id))
      cryptic.assign_attributes(
        attributes.except(:source_id).merge(
          cryptic_type: CrypticType.find_by!(code: "doble_definicion"),
          difficulty: Difficulty.find_by!(code: "medio"),
          indicators: [],
          material: [],
          active: true,
          author: "Seed de estadísticas",
          explanation: "Críptico de doble definición para datos de demostración."
        )
      )
      cryptic.save!
    end
  end
  private_class_method :seed_extra_cryptics

  def self.seed_players
    players = {}
    PLAYER_NAMES.each_with_index do |name, index|
      player = Player.find_or_initialize_by(name: name)
      player.blocked = false
      player.created_at = month_start(index)
      player.save!
      players[name] = player
    end
    players
  end
  private_class_method :seed_players

  def self.seed_solved_games(players)
    PLAYER_SOLVES.each do |player_name, solved_cryptics|
      solved_cryptics.each do |source_id, days_ago|
        player = players.fetch(player_name)
        cryptic = Cryptic.find_by!(source_id: source_id)
        finished_at = days_ago.days.ago
        game = Game.find_or_initialize_by(player: player, cryptic: cryptic)
        game.assign_attributes(
          status: Game::STATUSES[:won],
          started_at: finished_at - 90.seconds,
          finished_at: finished_at,
          attempts_count: 2,
          hints_used: 0,
          duration_seconds: 90,
          points: 0,
          daily: false
        )
        game.points = ScoreCalculator.call(game)
        game.save!
      end
    end
  end
  private_class_method :seed_solved_games

  def self.seed_in_progress_game(players)
    player = players.fetch("Stats Diego")
    cryptic = Cryptic.find_by!(source_id: "seed-cryptic-003")
    game = Game.find_or_initialize_by(player: player, cryptic: cryptic)
    game.assign_attributes(
      status: Game::STATUSES[:in_progress],
      started_at: 2.days.ago,
      finished_at: nil,
      attempts_count: 1,
      hints_used: 0,
      duration_seconds: nil,
      points: 0,
      daily: false
    )
    game.save!
  end
  private_class_method :seed_in_progress_game

  def self.month_start(months_ago)
    return Time.current.beginning_of_day - 1.hour if months_ago.zero?

    Time.current.advance(months: -months_ago).beginning_of_month + 14.days + 12.hours
  end
  private_class_method :month_start
end
