require 'open-uri'

# Initialize the TMDB service
tmdb_service = TmdbService.new
config = Tmdb::Configuration.get
base_url = config.images.base_url

# Clear existing data
Content.destroy_all
Genre.destroy_all

# Fetch and map genres
genres_data = TmdbService.fetch_genres
genres_map = genres_data.each_with_object({}) do |genre, hash|
  hash[genre.id] = genre.name
end

# Function to create or update content with genres and posters
def seed_movie(movie_data, genres_map, base_url)
  return unless movie_data

  # Create or update content for each movie
  content = Content.find_or_initialize_by(tmdb_id: movie_data.id)
  content.title = movie_data.title
  content.description = movie_data.overview
  content.release_year = movie_data.release_date&.split('-')&.first
  content.content_type = 'movie'
  content.poster_path = movie_data.poster_path

  if content.save
    puts "Created/Updated: #{content.title}"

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

    # Attach poster if available
    if content.poster_path
      poster_url = "#{base_url}w500#{content.poster_path}"
      content.poster_image.attach(io: URI.open(poster_url), filename: "#{content.title.parameterize}.jpg")
      puts "Attached poster for: #{content.title}"
    end
  end
end

# Seed popular movies (example logic remains the same)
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

puts "Seeded #{movies_seeded} popular movies."

# Seed movies based on user search input
puts "Enter a search query to seed specific movies:"
user_query = gets.chomp

searched_movies = tmdb_service.fetch_movies_by_query(user_query)

if searched_movies.any?
  searched_movies.each do |movie_data|
    seed_movie(movie_data, genres_map, base_url)
  end
  puts "Seeded movies based on your search query: '#{user_query}'."
else
  puts "No movies found for your search query: '#{user_query}'."
end

puts "Seeded #{Content.count} total movies."
