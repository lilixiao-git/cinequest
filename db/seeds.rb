# db/seeds.rb

require 'open-uri'

# Clear previous data
WatchlistItem.destroy_all
Content.destroy_all
Genre.destroy_all

# Initialize TMDB service
tmdb_service = TmdbService.new
config = Tmdb::Configuration.get
base_url = config.images.base_url

# Fetch genres
genres_data = tmdb_service.fetch_all_genres
genres_map = genres_data.each_with_object({}) do |(id, name), hash|
  hash[id] = name
end

# Seed movies from TMDB
def seed_movie(movie_data, genres_map, base_url)
  return unless movie_data

  content = Content.find_or_initialize_by(tmdb_id: movie_data.id)
  content.title = movie_data.title
  content.description = movie_data.overview
  content.release_year = movie_data.release_date&.split('-')&.first
  content.content_type = 'movie'
  content.poster_path = movie_data.poster_path

  directors = Tmdb::Movie.director(movie_data.id)
  director_name = directors.first&.name || 'Unknown Director'
  top_actors = TmdbService.new.fetch_top_actors(movie_data.id)

  movie_ratings = Tmdb::Movie.detail(movie_data.id)
  tmdb_rating = movie_ratings['vote_average']

  content.director = director_name
  content.actors = top_actors.join(', ') || 'Unknown Actors'
  content.tmdb_rating = tmdb_rating

  if content.save
    puts "Created/Updated: #{content.title}"
    puts "Director: #{content.director}"

    if movie_data.genre_ids.present?
      movie_data.genre_ids.each do |genre_id|
        genre_name = genres_map[genre_id]
        if genre_name
          genre = Genre.find_or_create_by(name: genre_name)
          content.genres << genre unless content.genres.include?(genre)
        end
      end
    end

    if content.poster_path
      poster_url = "#{base_url}w500#{content.poster_path}"
      content.poster_image.attach(io: URI.open(poster_url), filename: "#{content.title.parameterize}.jpg")
      puts "Attached poster for: #{content.title}"
    end
  end
end

# Seed the top 500 movies
total_movies_to_seed = 250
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

puts "Seeding complete! Total movies seeded: #{movies_seeded}"
