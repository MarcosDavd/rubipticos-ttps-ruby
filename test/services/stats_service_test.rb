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

    assert_equal [[cryptics(:toro), 1]], results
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
end
