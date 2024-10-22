require 'open-uri'

WatchlistItem.destroy_all
ActorsContent.delete_all
DirectorsContent.delete_all
Badge.delete_all
Actor.delete_all
Director.delete_all
ContentGenre.destroy_all
WatchedContent.destroy_all
Genre.delete_all
Review.delete_all
Content.delete_all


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

  detailed_movie_data = tmdb_service.fetch_movies([ movie_data.id ]).first

  detailed_movie = Tmdb::Movie.detail(movie_data.id)

  if detailed_movie.genres.present?
    genres = detailed_movie.genres.map do |genre|
      Genre.find_or_create_by(tmdb_id: genre.id) do |g|
        g.name = genre.name
      end
    end
    puts "Mapped genres for #{detailed_movie.title}: #{genres.map(&:name).join(', ')}"
    content.genres = genres
  else
    puts "No genres found for #{detailed_movie.title}: #{detailed_movie.genres.inspect}"
  end

  director_data = detailed_movie_data.director
  if director_data && director_data[:id]
    director = Director.find_or_initialize_by(name: director_data[:name]) do |d|
      d.picture = director_data[:picture]
    end

    director.save unless director.persisted?  # Ensure the director is saved

    content.directors << director unless content.directors.include?(director)
  else
    puts "No director found for movie: #{content.title}"
  end

  top_actors = detailed_movie_data.actors
  top_actors.each do |actor_data|
    actor = Actor.find_or_initialize_by(name: actor_data[:name]) do |a|
      a.picture = tmdb_service.fetch_actor_pic(actor_data[:id])
    end

    actor.save unless actor.persisted?  # Ensure the actor is saved

    content.actors << actor unless content.actors.include?(actor)
  end

  if content.poster_path
    poster_url = "#{base_url}w500#{content.poster_path}"
    begin
      content.poster_image.attach(io: URI.open(poster_url), filename: "#{content.title.parameterize}.jpg")
      puts "Attached poster for: #{content.title}"
    rescue => e
      puts "Failed to attach poster for #{content.title}: #{e.message}"
    end
  end


  if content.save
    puts "Created/Updated: #{content.title} with Directors: #{content.directors.map(&:name).join(', ')} with Genres: #{content.genres.map(&:name).join(', ')}"
  else
    puts "Failed to save content: #{content.errors.full_messages.join(', ')}"
  end
end


total_movies_to_seed = 13550
movies_seeded = 0
page_number = 1

while movies_seeded < total_movies_to_seed
  popular_movies_data = tmdb_service.fetch_popular_movies(page_number)

  break if popular_movies_data.empty?

  popular_movies_data.each do |movie_data|
    seed_movie(movie_data, base_url, tmdb_service)
    movies_seeded += 1
    break if movies_seeded >= total_movies_to_seed
  end

  page_number += 1
end

puts "Seeding complete! Total movies seeded: #{movies_seeded}"

puts "Updated existing movies with director and actor images."
