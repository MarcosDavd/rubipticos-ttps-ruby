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
    reset_at = Setting.current.leaderboard_reset_at if points_tab?

    Player.includes(games: { cryptic: :difficulty }).to_a.each_with_object([]) do |player, metrics|
      next if player.blocked

      games = player.games.select { |game| game.status == Game::STATUSES[:won] }
      games.select! { |game| game.finished_at && game.finished_at >= reset_at } if reset_at
      games.select! do |game|
        game.finished_at && week_range.cover?(game.finished_at)
      end if @tab == "weekly"
      if points_tab? && @difficulty_code
        games.select! { |game| game.cryptic.difficulty.code == @difficulty_code }
      end

      solved_games = games.uniq(&:cryptic_id)
      durations = solved_games.filter_map(&:duration_seconds)
      no_hint_solves = solved_games.count { |game| game.hints_used.zero? }

      metrics << {
        player: player,
        points: solved_games.sum(&:points),
        solved_count: solved_games.size,
        average_resolution_seconds: durations.empty? ? nil : durations.sum.to_f / durations.size,
        no_hints_percentage: solved_games.empty? ? 0.0 : (100.0 * no_hint_solves / solved_games.size).round(1)
      }
    end
  end

  def week_range
    @week_range ||= begin
      week_start = @today.beginning_of_week(:monday).beginning_of_day
      week_end = @today.end_of_week(:monday).end_of_day
      week_start..week_end
    end
  end

  def points_tab?
    %w[weekly historical].include?(@tab)
  end

  def build_entry(metrics)
    player = metrics.fetch(:player)
    {
      player: player,
      points: metrics.fetch(:points),
      solved_count: metrics.fetch(:solved_count),
      average_resolution_seconds: metrics.fetch(:average_resolution_seconds),
      no_hints_percentage: metrics.fetch(:no_hints_percentage),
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
