class ContentsController < ApplicationController
  def index
    @contents = Content.all
    tmdb_service = TmdbService.new
    @movies = tmdb_service.fetch_popular_movies
  end

  def show
    @content = Content.find_by(id: params[:id])

    Rails.logger.info("Content loaded: #{@content.inspect}")

    if @content.nil?
      tmdb_service = TmdbService.new
      tmdb_movie = tmdb_service.fetch_movie_by_id(params[:id])

      if tmdb_movie
        director = tmdb_service.fetch_director(tmdb_movie.id)
        actors = tmdb_service.fetch_top_actors(tmdb_movie.id)

        @content = Content.new(
          title: tmdb_movie.title,
          release_year: tmdb_movie.release_date[0..3],
          description: tmdb_movie.overview,
          director: director,
          actors: actors.join(', '),
          poster_path: tmdb_movie.poster_path,
          tmdb_rating: tmdb_movie.vote_average,
          content_type: "movie"
        )

        tmdb_movie.genres.each do |genre|
          genre_record = Genre.find_or_create_by(name: genre.name)
          @content.genres << genre_record
        end

        if @content.save
          Rails.logger.info("New content saved: #{@content.inspect}")
        else
          Rails.logger.error("Failed to save content: #{@content.errors.full_messages}")
        end
      else
        flash[:alert] = "Content not found."
        redirect_to contents_path and return
      end
    end
  end

def search
  @query = params[:query]
  tmdb_service = TmdbService.new
  tmdb_movies = tmdb_service.fetch_movies_by_query(@query) || []

  @contents = tmdb_movies.map do |tmdb_movie|
    existing_content = Content.find_or_initialize_by(tmdb_id: tmdb_movie.id) do |content|
      content.title = tmdb_movie.title
      content.release_year = tmdb_movie.release_date[0..3].to_i
      content.description = tmdb_movie.overview
      content.poster_path = tmdb_movie.poster_path
      content.tmdb_rating = tmdb_movie.vote_average
      content.content_type = "movie"
    end

    unless existing_content.persisted?
      director = tmdb_service.fetch_director(tmdb_movie.id)
      actors = tmdb_service.fetch_top_actors(tmdb_movie.id)

      existing_content.director = director
      existing_content.actors = actors.join(', ')

      if existing_content.save
        existing_content.attach_poster_image
        Rails.logger.info("Content saved: #{existing_content.inspect}")

        if tmdb_movie.genres.present?
          tmdb_movie.genres.each do |genre|
            genre_record = Genre.find_or_create_by(name: genre.name)
            existing_content.genres << genre_record
          end
        end
      else
        Rails.logger.error("Failed to save content: #{existing_content.errors.full_messages}")
      end
    end

    existing_content
  end
end
end
