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
      director = fetch_director(id)

      top_actors = fetch_top_actors(id)

      OpenStruct.new(
        id: response.id,
        title: response.title,
        overview: response.overview,
        poster_path: response.poster_path,
        genre_ids: response.genres.map(&:id),
        director: director || 'Unknown Director',
        actors: top_actors.join(', ') || 'Unknown Actors'
      )
    end
  end

  def fetch_top_actors(movie_id, limit = 5)
    cast = Tmdb::Movie.cast(movie_id)
    top_actors = cast.first(limit).map { |actor| actor['name'] }
    top_actors.presence || ['Unknown Actors']
  end

    def fetch_director(movie_id)
    directors = Tmdb::Movie.director(movie_id)
    director = directors.find { |person| person.job == 'Director' }
    director&.name || 'Unknown Director'
  end

  def fetch_movie_details(movie_id)
    Tmdb::Movie.detail(movie_id)
  end

  def fetch_movies_by_query(query)
    Tmdb::Search.movie(query).results
  end

  def fetch_movie_by_id(movie_id)
    Tmdb::Movie.detail(movie_id)
  end
end
