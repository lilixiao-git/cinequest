class LeaderboardsController < ApplicationController
  def index
    @leaderboards = Leaderboard.includes(:user).order(score: :desc) 
  end
end
