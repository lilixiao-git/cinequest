class HomeController < ApplicationController
  def index
    tmdb_service = TmdbService.new
    @movies = tmdb_service.fetch_popular_movies.first(4)
  end
end
