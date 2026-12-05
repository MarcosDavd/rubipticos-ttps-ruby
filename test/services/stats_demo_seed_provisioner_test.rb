require "test_helper"

class StatsDemoSeedProvisionerTest < ActiveSupport::TestCase
  test "seeds ten solved cryptics for Stats Ana without duplicating games" do
    CrypticTypeProvisioner.call
    DifficultyProvisioner.call
    CrypticSeedProvisioner.call
    StatsDemoSeedProvisioner.call

    ana = Player.find_by!(name: "Stats Ana")
    solved_games = ana.games.where(status: Game::STATUSES[:won])
    assert_equal 10, solved_games.distinct.count(:cryptic_id)
    initial_game_count = ana.games.count

    StatsDemoSeedProvisioner.call

    assert_equal initial_game_count, ana.games.count
    assert_equal 10, ana.games.where(status: Game::STATUSES[:won]).distinct.count(:cryptic_id)

    ranking = StatsService.most_solved_cryptics
    assert_equal(
      ["seed-cryptic-001", "seed-cryptic-002", "seed-cryptic-003"],
      ranking.map { |cryptic, _count| cryptic.source_id }
    )
    assert_equal [4, 3, 2], ranking.map(&:last)
  end
end
