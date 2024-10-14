require "themoviedb-api"
require "open-uri"

class TmdbService
  def fetch_popular_movies
    Tmdb::Movie.popular.results
  end

  def fetch_latest_movies
    Tmdb::Movie.latest
  end
end
