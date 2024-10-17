class ContentsController < ApplicationController
  def index
    @contents = Content.all
    tmdb_service = TmdbService.new
    @movies = tmdb_service.fetch_popular_movies
  end
  def show
    @content = Content.find_by(id: params[:id])

    # Only fetch from TMDB if @content is nil (not in the database)
    if @content.nil?
      tmdb_service = TmdbService.new
      tmdb_movie = tmdb_service.fetch_movie_by_id(params[:id])

      if tmdb_movie
        # Check if content with the same tmdb_id already exists
        existing_content = Content.find_by(tmdb_id: tmdb_movie.id)

        if existing_content
          # If content with the tmdb_id exists, use it instead of creating a new one
          @content = existing_content
          Rails.logger.info("Content already exists with tmdb_id: #{@content.tmdb_id}")
        else
          # Fetch director and actors from TMDB
          director = tmdb_service.fetch_director(tmdb_movie.id)
          actors = tmdb_service.fetch_top_actors(tmdb_movie.id)

          # Create the Content object but DO NOT SAVE IT
          @content = Content.new(
            id: tmdb_movie.id,
            title: tmdb_movie.title,
            release_year: tmdb_movie.release_date[0..3],
            description: tmdb_movie.overview,
            director: director,
            actors: actors.join(', '),
            poster_path: tmdb_movie.poster_path,
            tmdb_rating: tmdb_movie.vote_average,
            content_type: "movie"
          )

          # Add genres to @content (without saving)
          tmdb_movie.genres.each do |genre|
            genre_record = Genre.find_or_create_by(name: genre.name)
            @content.genres << genre_record
          end

          # Log fetched data without saving to the database
          Rails.logger.info("Fetched content but not saved: #{@content.inspect}")
        end
      else
        flash[:alert] = "Content not found."
        redirect_to contents_path and return
      end
    end

    Rails.logger.info("Content loaded: #{@content.inspect}")
  end

  def search
    @query = params[:query]
    tmdb_service = TmdbService.new

    tmdb_movies = tmdb_service.fetch_movies_by_query(@query) || []

    @contents = tmdb_movies.map do |tmdb_movie|
      {
        id: tmdb_movie.id,
        title: tmdb_movie.title,
        release_year: tmdb_movie.release_date[0..3].to_i,
        description: tmdb_movie.overview,
        poster_path: tmdb_movie.poster_path,
        tmdb_rating: tmdb_movie.vote_average,
        director: tmdb_service.fetch_director(tmdb_movie.id),
        actors: tmdb_service.fetch_top_actors(tmdb_movie.id).join(', '),
        genres: tmdb_movie.genres&.map(&:name) || []
      }
    end

    if @contents.empty?
      flash[:alert] = "No movies found for your query."
    end
  end
end
