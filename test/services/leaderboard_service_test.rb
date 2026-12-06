require "test_helper"

class LeaderboardServiceTest < ActiveSupport::TestCase
  test "uses stored points and calculates game metrics for the leaderboard" do
    result = LeaderboardService.new.leaderboard
    entry = result[:entries].find { |item| item[:player] == players(:one) }

    assert_equal games(:one).points, entry[:points]
    assert_equal 1, entry[:solved_count]
    assert_equal 45.0, entry[:average_resolution_seconds]
    assert_equal 100.0, entry[:no_hints_percentage]
  end

  test "filters won games by difficulty without including unfinished games" do
    player = players(:two)
    game = Game.create!(
      player: player,
      cryptic: cryptics(:toro),
      status: Game::STATUSES[:won],
      started_at: 60.seconds.ago,
      finished_at: Time.current,
      attempts_count: 2,
      hints_used: 1,
      duration_seconds: 60,
      points: 73
    )

    result = LeaderboardService.new(difficulty_code: "facil").leaderboard
    entry = result[:entries].find { |item| item[:player] == player }

    assert_equal 73, entry[:points]
    assert_equal 1, entry[:solved_count]
    assert_equal 60.0, entry[:average_resolution_seconds]
  end

  test "weekly tab includes only wins finished in the requested week" do
    today = Date.current
    today_at_noon = Time.zone.local(today.year, today.month, today.day, 12)
    games(:one).update!(finished_at: today_at_noon)
    games(:two).update!(
      status: Game::STATUSES[:won],
      finished_at: today_at_noon - 8.days,
      duration_seconds: 90,
      points: 42
    )

    weekly = LeaderboardService.new(tab: :weekly, today: today).leaderboard
    historical = LeaderboardService.new(tab: :historical, today: today).leaderboard

    assert_equal 1, weekly[:entries].find { |entry| entry[:player] == players(:one) }[:solved_count]
    assert_equal 0, weekly[:entries].find { |entry| entry[:player] == players(:two) }[:solved_count]
    assert_equal 1, historical[:entries].find { |entry| entry[:player] == players(:two) }[:solved_count]
  end

  test "orders the streak tab by active streak and derives badges from best streak" do
    player = players(:one)
    player.update!(
      current_streak: 8,
      best_streak: 9,
      last_played_on: Date.current
    )

    result = LeaderboardService.new(tab: :best_streaks).leaderboard
    entry = result[:entries].find { |item| item[:player] == player }

    assert_equal player, result[:entries].first[:player]
    assert_equal 8, entry[:active_streak]
    assert_equal "Plata", entry[:streak_badge][:label]
  end
end
