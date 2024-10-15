require "themoviedb-api"
require "open-uri"

class TmdbService
  def fetch_popular_movies(page = 1)
    Tmdb::Movie.popular(page: page).results
  end

  def fetch_latest_movies
    Tmdb::Movie.latest
  end

  def self.fetch_genres
    Tmdb::Genre.movie_list
  end

  def fetch_movies(movie_ids)
    movie_ids.map do |id|
      response = Tmdb::Movie.detail(id)
      OpenStruct.new(
        id: response.id,
        title: response.title,
        overview: response.overview,
        poster_path: response.poster_path,
        genre_ids: response.genres.map(&:id)
      )
    end
  end

  def fetch_lord_of_the_rings_movies
    Tmdb::Search.movie("Lord of the Rings").results
  end
end
