class HomeController < ApplicationController
  def index
    tmdb_service = TmdbService.new
    @random_movies = tmdb_service.fetch_popular_movies.take(6) # Use 'take' instead of 'limit'
  end



  def random_movies
    @random_movies = Content.includes(:genres).order("RANDOM()").limit(4)
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to root_path }
    end
  end
end
