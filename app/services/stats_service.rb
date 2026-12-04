class StatsService
  # Devuelve [Cryptic, count] del más jugado (o nil si no hay partidas)
  def self.most_played_cryptic_with_count(days)
    range = days.to_i.days.ago..Time.current
    counts = Game.where(started_at: range).group(:cryptic_id).count
    return nil if counts.empty?

    top_id, top_count = counts.max_by { |_id, count| count }
    [Cryptic.find_by(id: top_id), top_count]
  end

  # Si querés mantener tu método anterior pero como método de clase:
  def self.game_most_played_last_x_days(days)
    range = days.to_i.days.ago..Time.current
    counts = Game.where(started_at: range).group(:cryptic_id).count
    return [] if counts.empty?

    top_count = counts.values.max
    counts.select { |_id, count| count == top_count }
          .filter_map { |id, count| [Cryptic.find_by(id: id)&.clue, count] }
  end

  def self.percentage_of_cryptics_solved_by_user(user_id)
    total_games = Game.where(player_id: user_id).count
    return 0 if total_games.zero?

    solved_games = Game.where(player_id: user_id, status: "completed").count
    (solved_games.to_f / total_games * 100).round(2)
  end
end