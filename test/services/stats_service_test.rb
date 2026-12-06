require "test_helper"

class StatsServiceTest < ActiveSupport::TestCase
  test "uses all history when registration chart dates are omitted" do
    registrations = StatsService.players_registrations_by_month

    assert_equal Player.count, registrations.values.sum
  end

  test "groups registered accounts by month and fills empty months in the selected range" do
    players(:one).update_column(:created_at, Time.zone.local(2026, 10, 15, 12))
    players(:two).update_column(:created_at, Time.zone.local(2026, 12, 2, 12))

    registrations = StatsService.players_registrations_by_month(
      Date.new(2026, 10, 1),
      Date.new(2026, 12, 31)
    )

    assert_equal(
      {
        "2026-10" => 1,
        "2026-11" => 0,
        "2026-12" => 1
      },
      registrations
    )
  end

  test "returns up to three most solved cryptics in the selected period" do
    results = StatsService.most_solved_cryptics(
      Date.new(2026, 12, 2),
      Date.new(2026, 12, 2)
    )

    assert_equal [ [ cryptics(:toro), 1 ] ], results
  end

  test "calculates selected player's percentage of active cryptics solved in the period" do
    result = StatsService.solved_percentage_for_player(
      players(:one),
      Date.new(2026, 12, 2),
      Date.new(2026, 12, 2)
    )

    assert_equal 1, result[:solved_count]
    assert_equal 2, result[:total_count]
    assert_equal 50.0, result[:percentage]
  end
  test "calculates statistics for a cryptic" do
  cryptic = cryptics(:toro)

  Game.create!(
    player: players(:two),
    cryptic: cryptic,
    status: Game::STATUSES[:lost],
    started_at: 2.minutes.ago,
    finished_at: Time.current,
    attempts_count: 5,
    hints_used: 0,
    duration_seconds: 120,
    points: 0
  )

  statistics = StatsService.cryptic_statistics(cryptic)

  assert_equal 2, statistics[:played_count]
  assert_equal 2, statistics[:finished_count]
  assert_equal 1, statistics[:won_count]
  assert_equal 50.0, statistics[:solved_percentage]
  assert_equal 45.0, statistics[:average_resolution_seconds]
end

test "returns no resolution metrics when there are no finished games" do
  cryptic = cryptics(:camisa)

  Game.create!(
    player: players(:one),
    cryptic: cryptic,
    status: Game::STATUSES[:pending],
    attempts_count: 0,
    hints_used: 0,
    points: 0
  )

  statistics = StatsService.cryptic_statistics(cryptic)

  assert_equal 1, statistics[:played_count]
  assert_equal 0, statistics[:finished_count]
  assert_nil statistics[:solved_percentage]
  assert_nil statistics[:average_resolution_seconds]
end
end
