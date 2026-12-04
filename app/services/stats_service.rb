class StatsService
  def self.filter_by_period(scope, column, from, to)
    return scope if from.blank? || to.blank?

    start_date = from.to_date
    end_date = to.to_date
    raise ArgumentError, "La fecha desde no puede ser posterior a la fecha hasta" if start_date > end_date

    scope.where(column => start_date.beginning_of_day..end_date.end_of_day)
  end

  def self.user_registrations_by_month(from = nil, to = nil)
    users = filter_by_period(User.all, :created_at, from, to)
    counts = users.group("strftime('%Y-%m', users.created_at)").count
    return {} if counts.empty? && (from.blank? || to.blank?)

    start_month = if from.present? && to.present?
                    from.to_date.beginning_of_month
                  else
                    Date.strptime(counts.keys.first, "%Y-%m").beginning_of_month
                  end

    end_month = if from.present? && to.present?
                  to.to_date.beginning_of_month
                else
                  Date.strptime(counts.keys.last, "%Y-%m").beginning_of_month
                end

    monthly_counts = {}
    month = start_month
    while month <= end_month
      label = month.strftime("%Y-%m")
      monthly_counts[label] = counts.fetch(label, 0)
      month = month.next_month
    end

    monthly_counts
  end

  def self.most_solved_cryptics(from = nil, to = nil)
    games = Game.where(status: "solved")
    games = filter_by_period(games, :finished_at, from, to)
    counts = games.group(:cryptic_id).count
    return [] if counts.empty?

    top_counts = counts.sort_by { |cryptic_id, count| [-count, cryptic_id] }.first(3)
    cryptics = Cryptic.where(id: top_counts.map(&:first)).index_by(&:id)

    top_counts.filter_map do |cryptic_id, count|
      cryptic = cryptics[cryptic_id]
      [cryptic, count] if cryptic
    end
  end

  def self.solved_percentage_for_player(player, from = nil, to = nil)
    return nil unless player

    active_cryptics_count = Cryptic.where(active: true).count
    games = Game.joins(:cryptic)
                .where(player_id: player.id, status: "solved", cryptics: { active: true })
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