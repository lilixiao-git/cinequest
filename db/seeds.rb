require 'open-uri'

tmdb_service = TmdbService.new
config = Tmdb::Configuration.get
base_url = config.images.base_url

WatchlistItem.destroy_all
Content.destroy_all
Genre.destroy_all

genres_data = TmdbService.fetch_genres
genres_map = genres_data.each_with_object({}) do |genre, hash|
  hash[genre.id] = genre.name
end

# Existing seed_movie method
def seed_movie(movie_data, genres_map, base_url)
  return unless movie_data

  # Fetch movie details
  content = Content.find_or_initialize_by(tmdb_id: movie_data.id)
  content.title = movie_data.title
  content.description = movie_data.overview
  content.release_year = movie_data.release_date&.split('-')&.first
  content.content_type = 'movie'
  content.poster_path = movie_data.poster_path

  # Fetch director and actors using the Tmdb::Movie methods
  directors = Tmdb::Movie.director(movie_data.id)
  director_name = directors.first&.name || 'Unknown Director'  # Safely extract the director's name

  top_actors = TmdbService.new.fetch_top_actors(movie_data.id)

  # Fetch ratings
  movie_ratings = Tmdb::Movie.detail(movie_data.id)
  tmdb_rating = movie_ratings['vote_average']

  # Set additional fields
  content.director = director_name
  content.actors = top_actors.join(', ') || 'Unknown Actors'
  content.tmdb_rating = tmdb_rating

  if content.save
    puts "Created/Updated: #{content.title}"
    puts "Director: #{content.director}"

    # Associate genres
    if movie_data['genre_ids'].present?
      movie_data['genre_ids'].each do |genre_id|
        genre_name = genres_map[genre_id]
        if genre_name
          genre = Genre.find_or_create_by(name: genre_name)
          content.genres << genre unless content.genres.include?(genre)
        end
      end
    end

    # Attach poster image if available
    if content.poster_path
      poster_url = "#{base_url}w500#{content.poster_path}"
      content.poster_image.attach(io: URI.open(poster_url), filename: "#{content.title.parameterize}.jpg")
      puts "Attached poster for: #{content.title}"
    end
  end
end

total_movies_to_seed = 10
movies_seeded = 0
page_number = 1

while movies_seeded < total_movies_to_seed
  popular_movies_data = tmdb_service.fetch_popular_movies(page_number)

  break if popular_movies_data.empty?

  popular_movies_data.each do |movie_data|
    seed_movie(movie_data, genres_map, base_url)
    movies_seeded += 1
    break if movies_seeded >= total_movies_to_seed
  end

  page_number += 1
end
