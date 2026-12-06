class StatsService
  def self.filter_by_period(scope, column, from, to)
    # Se aplica este método como filtro para todas las estadisticas, sino devuelve el total.
    return scope if from.blank? || to.blank?

    start_date = from.to_date
    end_date = to.to_date

    raise ArgumentError, "La fecha desde no puede ser posterior a la fecha hasta" if start_date > end_date

    scope.where(column => start_date.beginning_of_day..end_date.end_of_day)
  end

  def self.players_registrations_by_month(from = nil, to = nil)
    players = filter_by_period(Player.all, :created_at, from, to)
    counts = players.group("strftime('%Y-%m', players.created_at)").count

    return counts.sort.to_h if from.blank? || to.blank?

    month = from.to_date.beginning_of_month
    final_month = to.to_date.beginning_of_month
    registrations = {}

    while month <= final_month
      month_key = month.strftime("%Y-%m")
      registrations[month_key] = counts.fetch(month_key, 0)
      month = month.next_month
    end

    registrations
  end

  def self.most_solved_cryptics(from = nil, to = nil)
    games = Game.where(status: Game::STATUSES[:won])

    games = filter_by_period(games, :finished_at, from, to)

    counts = games.group(:cryptic_id).count
    return [] if counts.empty?

    top_counts = counts.sort_by { |cryptic_id, count| [ -count, cryptic_id ] }.first(3)
    cryptics = Cryptic.where(id: top_counts.map(&:first)).index_by(&:id)

    top_counts.filter_map do |cryptic_id, count|
      cryptic = cryptics[cryptic_id]
      [ cryptic, count ] if cryptic
    end
  end
  def self.cryptic_statistics(cryptic)
    started_games = cryptic.games.where.not(started_at: nil)
    finished_games = started_games.where(
      status: [
        Game::STATUSES[:won],
        Game::STATUSES[:lost],
        Game::STATUSES[:surrendered]
      ]
    )
    won_games = finished_games.where(status: Game::STATUSES[:won])

    finished_count = finished_games.count
    won_count = won_games.count

    {
      played_count: started_games.count,
      finished_count: finished_count,
      won_count: won_count,
      solved_percentage: finished_count.zero? ? nil : (won_count * 100.0 / finished_count).round(1),
      average_resolution_seconds: won_games.where.not(duration_seconds: nil).average(:duration_seconds)&.to_f
    }
  end
  def self.solved_percentage_for_player(player, from = nil, to = nil)
    return nil unless player

    active_cryptics_count = Cryptic.where(active: true).count

    games = Game.joins(:cryptic).where(
      player_id: player.id,
      status: Game::STATUSES[:won],
      cryptics: { active: true }
    )

    games = filter_by_period(games, :finished_at, from, to)

    solved_count = games.distinct.count(:cryptic_id)

    percentage = if active_cryptics_count.zero?
                   0.0
    else
                   (solved_count * 100.0 / active_cryptics_count).round(2)
    end

    {
      solved_count: solved_count,
      total_count: active_cryptics_count,
      percentage: percentage
    }
  end
end
