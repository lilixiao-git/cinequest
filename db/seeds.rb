require 'open-uri'

tmdb_service = TmdbService.new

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

  if movie.poster_path
    poster_url = "https://image.tmdb.org/t/p/w500#{movie.poster_path}"
    content.poster_image.attach(io: URI.open(poster_url), filename: "#{movie.title.parameterize}.jpg")
  end
end
puts "Seeded #{Content.count} movies."
