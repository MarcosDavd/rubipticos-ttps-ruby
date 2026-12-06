require "test_helper"

class LeaderboardDemoSeedProvisionerTest < ActiveSupport::TestCase
  setup do
    CrypticTypeProvisioner.call
    DifficultyProvisioner.call
    CrypticSeedProvisioner.call
    StatsDemoSeedProvisioner.call
    LeaderboardDemoSeedProvisioner.call
  end

  test "seeds leaderboard badges, active streaks and points from the score calculator" do
    result = LeaderboardService.new(tab: :best_streaks).leaderboard
    entries = result[:entries].index_by { |entry| entry[:player].name }

    assert_equal "Diamante", entries.fetch("Ranking Diamante")[:streak_badge][:label]
    assert_equal "Oro", entries.fetch("Ranking Oro")[:streak_badge][:label]
    assert_equal "Plata", entries.fetch("Ranking Plata")[:streak_badge][:label]
    assert_equal "Bronce", entries.fetch("Ranking Bronce")[:streak_badge][:label]
    assert_equal "Sin insignia", entries.fetch("Ranking Promesa")[:streak_badge][:label]
    assert_equal 0, entries.fetch("Ranking Inactivo")[:active_streak]
    assert_not entries.key?("Ranking Bloqueado")

    game = Player.find_by!(name: "Ranking Diamante").games.first
    assert_equal ScoreCalculator.call(game), game.points
    assert_operator game.points, :>, 0
    assert_operator Player.find_by!(name: "Ranking Diamante").games.sum(&:points), :>,
      Player.find_by!(name: "Ranking Promesa").games.sum(&:points)
  end

  test "can be run repeatedly without duplicating seeded players or games" do
    player = Player.find_by!(name: "Ranking Diamante")
    initial_game_count = player.games.count

    LeaderboardDemoSeedProvisioner.call

    assert_equal initial_game_count, player.reload.games.count
  end
end
