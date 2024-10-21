require "themoviedb-api"
require "open-uri"

class TmdbService
  def fetch_random_movies
  end

  def initialize
    @genres = fetch_all_genres
    puts "Fetched Genres: #{@genres.inspect}"  # Debug output
  end


  def fetch_all_genres
    Tmdb::Genre.movie_list.map { |g| [ g.id, g.name ] }.to_h
  end

  def fetch_popular_movies(page_number = 1)
    movies_data = Tmdb::Movie.popular(page: page_number).results
    movies_data.map do |movie|
      genres = map_genres(movie.genre_ids)
      puts "Movie ID: #{movie.id}, Genres: #{genres.inspect}"  # Debug output

      OpenStruct.new(
        id: movie.id,
        title: movie.title,
        overview: movie.overview,
        poster_path: movie.poster_path,
        backdrop_path: movie.backdrop_path,
        release_date: movie.release_date,
        vote_average: movie.vote_average,
        genres: genres
      )
    end
  end


  def map_genres(genre_ids)
    genre_ids.map { |id| @genres[id] || "Unknown Genre" }
  end

  def fetch_latest_movies
    Tmdb::Movie.latest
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
        director: director || "Unknown Director",
        actors: top_actors.join(", ") || "Unknown Actors"

      )
    end
  end

  def fetch_top_actors(movie_id, limit = 5)
    cast = Tmdb::Movie.cast(movie_id)
    top_actors = cast.first(limit).map do |actor|
      actor_pic = fetch_actor_pic(actor["id"])
      {
        id: actor["id"],
        name: actor["name"],
        picture: actor_pic
      }
    end

    top_actors.presence || [ { id: nil, name: "Unknown Actor", picture: nil } ]
  end

  def fetch_actor_pic(actor_id)
    images = Tmdb::Person.images(actor_id)

    if images && images["profiles"].present?
      profile_image = images["profiles"].first
      profile_image ? profile_image["file_path"] : nil
    else
      nil
    end
  end


  def fetch_director(movie_id)
    directors = Tmdb::Movie.director(movie_id)
    director = directors.find { |person| person.job == "Director" }

    if director
      director_pic = fetch_director_pic(director.id)
      { id: director.id, name: director.name, picture: director_pic }
    else
      { id: nil, name: "Unknown Director", picture: nil }
    end
  end

  def fetch_director_pic(director_id)
    images = Tmdb::Person.images(director_id)

    if images && images["profiles"].present?
      profile_image = images["profiles"].first
      profile_image ? profile_image["file_path"] : nil
    else
      nil
    end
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


  def fetch_movie_details_with_cast_and_crew(movie_id)
    movie = fetch_movie_by_id(movie_id)
    director = fetch_director(movie_id)
    actors = fetch_top_actors(movie_id)
    OpenStruct.new(
      movie: movie,
      director: director,
      actors: actors
    )
  end
end
