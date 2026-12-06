require "test_helper"

class Admin::PlayersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:one)
    @admin.update!(role: :admin)
    Setting.current.update!(leaderboard_reset_at: nil)
  end

  test "requires authentication" do
    get admin_players_path

    assert_redirected_to new_session_path
  end

  test "denies access to a score editor" do
    sign_in_as(users(:two))

    get admin_players_path

    assert_response :forbidden
  end

  test "admin sees each player's score and active streak" do
    sign_in_as(@admin)
    player = players(:one)
    player.update!(
      current_streak: 3,
      best_streak: 3,
      last_played_on: Date.current
    )
    games(:one).update!(finished_at: Time.current, points: 123)

    get admin_players_path

    assert_response :success
    assert_select "tbody tr", count: Player.count

    row = css_select("tbody tr").find do |element|
      element.css("td").first.text.strip == player.name
    end

    assert row
    assert_equal "123", row.css("td")[1].text.strip
    assert_equal "3", row.css("td")[2].text.strip
  end

  test "ranking excludes points from before the reset date" do
    sign_in_as(@admin)
    player = players(:one)
    games(:one).update!(finished_at: 1.minute.ago, points: 123)
    Setting.current.update!(leaderboard_reset_at: Time.current)

    get admin_players_path

    row = css_select("tbody tr").find do |element|
      element.css("td").first.text.strip == player.name
    end

    assert row
    assert_equal "0", row.css("td")[1].text.strip
  end

  test "blocking preserves the cookie and games, and can be undone" do
      post player_path, params: { player: { name: "PlayerBlockTest" } }
      player = Player.find_by!(name: "PlayerBlockTest")
      player_cookie = cookies["player_token"]
      assert player_cookie.present?

      sign_in_as(@admin)

      assert_no_difference("Game.count") do
        patch block_admin_player_path(player)
      end

      assert_redirected_to admin_players_path
      assert player.reload.blocked?

      get edit_player_path
      assert_response :success
      assert_equal player_cookie, cookies["player_token"]

      patch unblock_admin_player_path(player)

      assert_redirected_to admin_players_path
      assert_not player.reload.blocked?
    end
  test "reset starts a new ranking without deleting games or changing their points" do
    sign_in_as(@admin)
    game = games(:one)
    original_points = game.points

    assert_no_difference("Game.count") do
      patch reset_admin_players_path
    end

    assert_redirected_to admin_players_path
    assert Setting.current.reload.leaderboard_reset_at.present?
    assert_equal original_points, game.reload.points
  end
end
