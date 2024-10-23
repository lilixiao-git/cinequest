require 'open-uri'
require 'faker'

# Clear existing data
User.destroy_all
Discussion.destroy_all
Comment.destroy_all

# Seed fake users
avatars = [
  "avatars/avatar1.jpg", "avatars/avatar2.jpg", "avatars/avatar3.jpg",
  "avatars/avatar4.jpg", "avatars/avatar5.jpg", "avatars/avatar6.jpg",
  "avatars/avatar7.jpg", "avatars/avatar8.jpg", "avatars/avatar9.jpg"
]

10.times do |i|
  user = User.create!(
    username: Faker::Internet.username(specifier: 5..10),
    email: Faker::Internet.email,
    password: 'password', # Default password for all users
    avatar: avatars[i % avatars.length] # Assign avatars cyclically
  )
  puts "Created user: #{user.username}"
end

# Seed fake discussions
users = User.all

10.times do
  discussion = Discussion.create!(
    title: Faker::Movie.title,
    body: Faker::Lorem.paragraph(sentence_count: 10),
    user: users.sample, # Random user for each discussion
    created_at: Faker::Date.between(from: 30.days.ago, to: Date.today)
  )
  puts "Created discussion: #{discussion.title}"

  # Seed some fake comments for each discussion
  rand(3..10).times do
    Comment.create!(
      body: Faker::Lorem.sentence,
      user: users.sample, # Random user for each comment
      discussion: discussion
    )
  end
end

puts "Seeding completed!"





tmdb_service = TmdbService.new
config = Tmdb::Configuration.get
base_url = config.images.base_url

def seed_movie(movie_data, base_url, tmdb_service)
  return unless movie_data

  content = Content.find_or_initialize_by(tmdb_id: movie_data.id) do |c|
    c.title = movie_data.title
    c.description = movie_data.overview
    c.release_year = movie_data.release_date&.split('-')&.first
    c.content_type = 'movie'
    c.poster_path = movie_data.poster_path
    c.tmdb_rating = movie_data.vote_average
  end

  return if content.persisted?

  detailed_movie_data = tmdb_service.fetch_movies([movie_data.id]).first
  detailed_movie = Tmdb::Movie.detail(movie_data.id)

  if detailed_movie.genres.present?
    genres = detailed_movie.genres.map do |genre|
      Genre.find_or_create_by(tmdb_id: genre.id) do |g|
        g.name = genre.name
      end
    end
    content.genres = genres
  end

  director_data = detailed_movie_data.director
  if director_data && director_data[:id]
    director = Director.find_or_initialize_by(name: director_data[:name]) do |d|
      d.picture = director_data[:picture]
    end
    director.save unless director.persisted?
    content.directors << director unless content.directors.include?(director)
  end

  top_actors = detailed_movie_data.actors
  top_actors.each do |actor_data|
    actor = Actor.find_or_initialize_by(name: actor_data[:name]) do |a|
      a.picture = tmdb_service.fetch_actor_pic(actor_data[:id])
    end
    actor.save unless actor.persisted?
    content.actors << actor unless content.actors.include?(actor)
  end

  if content.poster_path
    poster_url = "#{base_url}w500#{content.poster_path}"
    begin
      content.poster_image.attach(io: URI.open(poster_url), filename: "#{content.title.parameterize}.jpg")
    rescue => e
      puts "Failed to attach poster for #{content.title}: #{e.message}"
    end
  end

  if content.save
    puts "Created: #{content.title} with Directors: #{content.directors.map(&:name).join(', ')} and Genres: #{content.genres.map(&:name).join(', ')}"
  else
    puts "Failed to save content: #{content.errors.full_messages.join(', ')}"
  end
end

total_movies_to_seed = 50000
movies_seeded = 0

(2005..2024).each do |year|
  (1..20).each do |page|
    movies = tmdb_service.fetch_discover_movies(page, year)
    break if movies.empty?

    movies.each do |movie_data|
      seed_movie(movie_data, base_url, tmdb_service)
      movies_seeded += 1
      break if movies_seeded >= total_movies_to_seed
    end

    break if movies_seeded >= total_movies_to_seed
  end
  break if movies_seeded >= total_movies_to_seed
end

puts "Seeding complete! Total movies seeded: #{movies_seeded}"
