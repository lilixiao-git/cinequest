require 'open-uri'

tmdb_service = TmdbService.new

config = Tmdb::Configuration.get
base_url = config.images.base_url

Content.destroy_all
movie_ids = [ 550, 299536, 597 ]

movie_ids.each do |id|
  movie_data = tmdb_service.fetch_movie_details(id)
  next unless movie_data

  content = Content.find_or_initialize_by(tmdb_id: movie_data['id'])
  content.title = movie_data['title']
  content.description = movie_data['overview']
  content.release_year = movie_data['release_date']&.split('-')&.first
  content.content_type = 'movie'
  content.poster_path = movie_data['poster_path']
  content.save!

  movie_data['genres'].each do |genre_data|
    genre = Genre.find_or_create_by(name: genre_data['name'])
    content.genres << genre unless content.genres.include?(genre)
  end

  if content.poster_path
    poster_url = "#{base_url}w500#{content.poster_path}"
    content.poster_image.attach(io: URI.open(poster_url), filename: "#{content.title.parameterize}.jpg")
  end
end

puts "Seeded #{Content.count} movies."
