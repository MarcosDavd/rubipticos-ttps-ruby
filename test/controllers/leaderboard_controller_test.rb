require "test_helper"

class LeaderboardControllerTest < ActionDispatch::IntegrationTest
  test "leaderboard is public and shows tabs and metrics" do
    get leaderboard_path

    assert_response :success
    assert_select "h1", "Tabla de posiciones"
    assert_select "a", text: "Esta semana"
    assert_select "a", text: "Histórico"
    assert_select "a", text: "Mejores rachas"
    assert_select "th", text: "Resueltos sin pistas"
  end

  test "best streaks tab does not render the difficulty filter" do
    get leaderboard_path, params: { tab: "best_streaks" }

    assert_response :success
    assert_select "select[name='difficulty']", count: 0
    assert_includes response.body, "Ordenada por racha activa"
  end
end
