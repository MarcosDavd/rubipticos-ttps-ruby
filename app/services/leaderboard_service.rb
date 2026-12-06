class LeaderboardService
  TOP_LIMIT = 20
  TABS = %w[weekly historical best_streaks].freeze

  def initialize(tab: :historical, difficulty_code: nil, current_player: nil, today: Date.current)
    @tab = tab.to_s
    raise ArgumentError, "Pestaña de tabla inválida: #{@tab}" unless TABS.include?(@tab)

    @difficulty_code = difficulty_code.presence
    @current_player = current_player
    @today = today.to_date
  end

  def leaderboard
    entries = player_metrics.map { |player| build_entry(player) }
    sort_entries(entries)
    entries.each_with_index { |entry, index| entry[:position] = index + 1 }

    current_player_entry = entries.find do |entry|
      entry[:player].id == @current_player&.id
    end

    {
      entries: entries.first(TOP_LIMIT),
      current_player_entry: current_player_entry,
      current_player_in_top: current_player_entry && current_player_entry[:position] <= TOP_LIMIT,
      total_players: entries.size
    }
  end

  private

  def player_metrics
    games = won_games
    games = games.where(finished_at: week_range) if @tab == "weekly"
    games = games.joins(cryptic: :difficulty).where(difficulties: { code: @difficulty_code }) if points_tab? && @difficulty_code

    aggregates = games
      .select(
        "games.player_id",
        "COALESCE(SUM(games.points), 0) AS total_points",
        "COUNT(DISTINCT games.cryptic_id) AS solved_count",
        "AVG(games.duration_seconds) AS average_resolution_seconds",
        "SUM(CASE WHEN games.hints_used = 0 THEN 1 ELSE 0 END) AS no_hint_solved_count"
      )
      .group("games.player_id")

    Player
      .where(blocked: false)
      .joins(
        "LEFT OUTER JOIN (#{aggregates.to_sql}) leaderboard_games " \
        "ON leaderboard_games.player_id = players.id"
      )
      .select(
        "players.*",
        "COALESCE(leaderboard_games.total_points, 0) AS total_points",
        "COALESCE(leaderboard_games.solved_count, 0) AS solved_count",
        "leaderboard_games.average_resolution_seconds AS average_resolution_seconds",
        "CASE WHEN COALESCE(leaderboard_games.solved_count, 0) = 0 THEN 0 " \
        "ELSE ROUND(100.0 * leaderboard_games.no_hint_solved_count / " \
        "leaderboard_games.solved_count, 1) END AS no_hints_percentage"
      )
      .to_a
  end

  def won_games
    Game.where(status: Game::STATUSES[:won])
  end

  def week_range
    week_start = @today.beginning_of_week(:monday).beginning_of_day
    week_end = @today.end_of_week(:monday).end_of_day
    week_start..week_end
  end

  def points_tab?
    %w[weekly historical].include?(@tab)
  end

  def build_entry(player)
    {
      player: player,
      points: player.total_points.to_i,
      solved_count: player.solved_count.to_i,
      average_resolution_seconds: player.average_resolution_seconds&.to_f,
      no_hints_percentage: player.no_hints_percentage.to_f,
      active_streak: player.active_streak,
      best_streak: player.best_streak,
      streak_badge: streak_badge_for(player.best_streak)
    }
  end

  def streak_badge_for(best_streak)
    return { label: "Diamante", css_class: "text-bg-info" } if best_streak >= 30
    return { label: "Oro", css_class: "text-bg-warning" } if best_streak >= 14
    return { label: "Plata", css_class: "text-bg-light" } if best_streak >= 7
    return { label: "Bronce", css_class: "text-bg-secondary" } if best_streak >= 3

    { label: "Sin insignia", css_class: "text-bg-secondary" }
  end

  def sort_entries(entries)
    if @tab == "best_streaks"
      entries.sort_by! do |entry|
        [ -entry[:active_streak], entry[:player].name.downcase, entry[:player].id ]
      end
    else
      entries.sort_by! do |entry|
        average = entry[:average_resolution_seconds]
        [
          -entry[:points],
          average.nil? ? 1 : 0,
          average || Float::INFINITY,
          entry[:player].name.downcase,
          entry[:player].id
        ]
      end
    end
  end
end
