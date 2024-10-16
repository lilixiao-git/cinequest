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

  def fetch_movie_details(movie_id)
    Tmdb::Movie.detail(movie_id)
  end

  def fetch_movie_credits(movie_id)
    details = Tmdb::Movie.detail(movie_id, append_to_response: 'credits')
    credits = details['credits'] || { 'cast' => [], 'crew' => [] }

    {
      cast: credits['cast'],
      crew: credits['crew']
    }
  end

  def fetch_movie_ratings(movie_id)
    Tmdb::Movie.reviews(movie_id)
  end
end
