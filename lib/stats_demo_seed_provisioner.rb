require "securerandom"

class StatsDemoSeedProvisioner
  USER_MONTHS_AGO = [3, 2, 1, 0].freeze
  PLAYER_NAMES = ["Stats Ana", "Stats Bruno", "Stats Carla", "Stats Diego"].freeze
  PLAYER_SOLVES = {
    "Stats Ana" => {
      "cr-001" => 75,
      "cr-002" => 62,
      "cr-003" => 50,
      "cr-004" => 43,
      "cr-005" => 36,
      "cr-006" => 29,
      "cr-007" => 22,
      "cr-008" => 15,
      "cr-009" => 8,
      "cr-010" => 2
    },
    "Stats Bruno" => {
      "cr-001" => 45,
      "cr-002" => 35
    },
    "Stats Carla" => {
      "cr-001" => 30,
      "cr-002" => 20,
      "cr-003" => 10
    },
    "Stats Diego" => {
      "cr-001" => 5
    }
  }.freeze

  def self.call
    seed_users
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
    cryptic = Cryptic.find_by!(source_id: "cr-003")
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
