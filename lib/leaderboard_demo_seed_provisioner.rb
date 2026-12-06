class LeaderboardDemoSeedProvisioner
  PLAYERS = [
    {
      name: "Ranking Diamante",
      current_streak: 34,
      best_streak: 42,
      days_since_played: 0,
      solves: [
        { source_id: "seed-cryptic-001", duration_seconds: 35, hints_used: 0, days_ago: 0 },
        { source_id: "seed-cryptic-003", duration_seconds: 120, hints_used: 1, days_ago: 1 },
        { source_id: "seed-cryptic-004", duration_seconds: 210, hints_used: 3, days_ago: 3 },
        { source_id: "seed-cryptic-005", duration_seconds: 75, hints_used: 0, days_ago: 12 }
      ]
    },
    {
      name: "Ranking Oro",
      current_streak: 17,
      best_streak: 20,
      days_since_played: 0,
      solves: [
        { source_id: "seed-cryptic-002", duration_seconds: 55, hints_used: 0, days_ago: 0 },
        { source_id: "seed-cryptic-006", duration_seconds: 180, hints_used: 2, days_ago: 2 },
        { source_id: "seed-cryptic-007", duration_seconds: 90, hints_used: 1, days_ago: 8 }
      ]
    },
    {
      name: "Ranking Plata",
      current_streak: 8,
      best_streak: 11,
      days_since_played: 0,
      solves: [
        { source_id: "seed-cryptic-001", duration_seconds: 50, hints_used: 1, days_ago: 0 },
        { source_id: "seed-cryptic-008", duration_seconds: 145, hints_used: 2, days_ago: 4 }
      ]
    },
    {
      name: "Ranking Bronce",
      current_streak: 4,
      best_streak: 6,
      days_since_played: 0,
      solves: [
        { source_id: "seed-cryptic-002", duration_seconds: 80, hints_used: 1, days_ago: 0 },
        { source_id: "seed-cryptic-009", duration_seconds: 160, hints_used: 3, days_ago: 5 }
      ]
    },
    {
      name: "Ranking Inactivo",
      current_streak: 0,
      best_streak: 31,
      days_since_played: 2,
      solves: [
        { source_id: "seed-cryptic-003", duration_seconds: 100, hints_used: 0, days_ago: 2 },
        { source_id: "seed-cryptic-006", duration_seconds: 220, hints_used: 3, days_ago: 10 },
        { source_id: "seed-cryptic-010", duration_seconds: 140, hints_used: 1, days_ago: 24 }
      ]
    },
    {
      name: "Ranking Promesa",
      current_streak: 1,
      best_streak: 2,
      days_since_played: 0,
      solves: [
        { source_id: "seed-cryptic-003", duration_seconds: 165, hints_used: 4, days_ago: 0 }
      ]
    },
    {
      name: "Ranking Bloqueado",
      current_streak: 40,
      best_streak: 40,
      days_since_played: 0,
      blocked: true,
      solves: [
        { source_id: "seed-cryptic-004", duration_seconds: 30, hints_used: 0, days_ago: 0 }
      ]
    }
  ].freeze

  def self.call
    players = seed_players
    seed_games(players)
  end

  def self.seed_players
    PLAYERS.each_with_object({}) do |attributes, players|
      player = Player.find_or_initialize_by(name: attributes.fetch(:name))
      player.assign_attributes(
        blocked: attributes.fetch(:blocked, false),
        current_streak: attributes.fetch(:current_streak),
        best_streak: attributes.fetch(:best_streak),
        last_played_on: Date.current - attributes.fetch(:days_since_played)
      )
      player.save!
      players[attributes.fetch(:name)] = player
    end
  end
  private_class_method :seed_players

  def self.seed_games(players)
    PLAYERS.each do |attributes|
      player = players.fetch(attributes.fetch(:name))
      attributes.fetch(:solves).each do |solve|
        cryptic = Cryptic.find_by!(source_id: solve.fetch(:source_id))
        finished_at = Time.zone.local(Date.current.year, Date.current.month, Date.current.day, 12) -
          solve.fetch(:days_ago).days
        game = Game.find_or_initialize_by(player: player, cryptic: cryptic)
        game.assign_attributes(
          status: Game::STATUSES[:won],
          started_at: finished_at - solve.fetch(:duration_seconds).seconds,
          finished_at: finished_at,
          attempts_count: 2,
          hints_used: solve.fetch(:hints_used),
          duration_seconds: solve.fetch(:duration_seconds),
          points: 0,
          daily: false
        )
        game.points = ScoreCalculator.call(game)
        game.save!
      end
    end
  end
  private_class_method :seed_games
end
