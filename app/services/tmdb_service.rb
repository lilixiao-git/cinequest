require "themoviedb-api"
require "open-uri"

class TmdbService
  attr_reader :genres

  def initialize
    @genres = fetch_all_genres
    puts "Fetched Genres: #{@genres.inspect}"  # Debug output
  end

  def fetch_all_genres
    Tmdb::Genre.movie_list.map { |g| [ g.id, g.name ] }.to_h
  end

  def fetch_discover_movies(page_number = 1, year = nil)
    options = {
      page: page_number,
      include_adult: false,
      sort_by: "popularity.desc"
    }
    options[:primary_release_year] = year if year

    Tmdb::Discover.movie(options).results
  end

  def fetch_popular_movies(page_number = 1)
    movies_data = Tmdb::Movie.popular(page: page_number, include_adult: false).results
    movies_data.map do |movie|
      puts "Movie ID: #{movie.id}, Genre IDs: #{movie.genre_ids.inspect}"  # Debug output

      genres = map_genres(movie.genre_ids)
      puts "Mapped Genres: #{genres.inspect}"  # Check mapped genres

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
      director: director, # Return the whole director hash
      actors: top_actors # Return the array of actors
    )
  end
end


def fetch_top_actors(movie_id, limit = 8)
  cast = Tmdb::Movie.cast(movie_id)
  top_actors = cast.first(limit).map do |actor|
    actor_pic = fetch_actor_pic(actor["id"]) || default_actor_picture
    {
      id: actor["id"],
      name: actor["name"],
      picture: actor_pic
    }
  end

  top_actors.presence || [ { id: nil, name: "Unknown Actor", picture: nil } ]
end


def fetch_actor_pic(actor_id)
  begin
    images = Tmdb::Person.images(actor_id)

    if images && images["profiles"].present?
      profile_image = images["profiles"].first
      profile_image ? "https://image.tmdb.org/t/p/w500#{profile_image['file_path']}" : nil
    else
      nil
    end
  rescue Tmdb::Error => e
    puts "Error fetching actor picture: #{e.message}"
    nil
  end
end




def fetch_director(movie_id)
  directors = Tmdb::Movie.director(movie_id)
  director = directors.find { |person| person.job == "Director" }

  if director
    director_pic = fetch_director_pic(director.id) || default_director_picture
    puts "Fetched Director: #{director.name}, Picture URL: #{director_pic}" # Debug output
    { id: director.id, name: director.name, picture: director_pic }
  else
    { id: nil, name: "Unknown Director", picture: default_director_picture }
  end
end





def fetch_director_pic(director_id)
  begin
    images = Tmdb::Person.images(director_id)

    if images && images["profiles"].present?
      profile_image = images["profiles"].first
      profile_image ? "https://image.tmdb.org/t/p/w500#{profile_image['file_path']}" : nil
    else
      nil
    end
  rescue Tmdb::Error => e
    puts "Error fetching director picture: #{e.message}"
    nil
  end
end


def fetch_movie_videos(movie_id)
  url = URI("https://api.themoviedb.org/3/movie/#{movie_id}/videos?language=en-US")
  api_key = ENV["TMDB_API_KEY"]

  http = Net::HTTP.new(url.host, url.port)
  http.use_ssl = true

  request = Net::HTTP::Get.new(url)
  request["accept"] = "application/json"
  request["Authorization"] = "Bearer #{api_key}"

  response = http.request(request)

  if response.is_a?(Net::HTTPSuccess)
    videos = JSON.parse(response.body)
    videos["results"]
  else
    puts "Error fetching videos: #{response.message}"
    []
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


private

def default_director_picture
  ActionController::Base.helpers.asset_path("default-director.png")
end

def default_actor_picture
  ActionController::Base.helpers.asset_path("headshot-white.png")
end
end
