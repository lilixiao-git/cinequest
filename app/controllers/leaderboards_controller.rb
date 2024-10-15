class LeaderboardsController < ApplicationController
  def index
    @leaderboards = Leaderboard.order(score: :desc)
  end
end
