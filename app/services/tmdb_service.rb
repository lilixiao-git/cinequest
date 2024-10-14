require "themoviedb-api"
require "open-uri"

class TmdbService
  def initialize
    Tmdb::Api.key(ENV["TMDB_API_KEY"])
  end

  def fetch_movie_details(movie_id)
    Tmdb::Movie.detail(movie_id)
  rescue Tmdb::Error => e
    Rails.logger.error("TMDB API Error: #{e.message}")
    nil
  end

  def search_movies(query, page = 1)
    Tmdb::Movie.find(query, page: page, include_adult: false)
  rescue Tmdb::Error => e
    Rails.logger.error("TMDB API Error: #{e.message}")
    nil
  end
end
