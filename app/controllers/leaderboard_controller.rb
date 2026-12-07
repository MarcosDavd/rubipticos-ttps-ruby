class LeaderboardController < ApplicationController
  allow_unauthenticated_access

  def index
    requested_tab = params[:tab].presence || "historical"
    @tab = LeaderboardService::TABS.include?(requested_tab) ? requested_tab : "historical"
    @difficulties = Difficulty.order(:name)

    requested_difficulty = params[:difficulty].presence
    @difficulty_code = @difficulties.find_by(code: requested_difficulty)&.code
    @invalid_difficulty =
      @tab != "best_streaks" && requested_difficulty.present? && @difficulty_code.nil?
    @difficulty_code = nil if @tab == "best_streaks"

    @leaderboard = LeaderboardService.new(
      tab: @tab,
      difficulty_code: @difficulty_code,
      current_player: current_player
    ).leaderboard
  end
end