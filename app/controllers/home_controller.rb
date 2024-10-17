class HomeController < ApplicationController
  def index
    @random_movies = Content.includes(:genres).order("RANDOM()").limit(6)
  end

  def random_movies
    @random_movies = Content.includes(:genres).order("RANDOM()").limit(4)
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to root_path }
    end
  end
end
