class ContentsController < ApplicationController
  def index
    tmdb_service = TmdbService.new
    @movies = tmdb_service.fetch_random_movies.first(4)
  end
  def show
    @content = Content.find_by(id: params[:id])

    # If @content is nil, try to fetch it from TMDb
    if @content.nil?
      tmdb_service = TmdbService.new
      tmdb_movie = tmdb_service.fetch_movie_by_id(params[:id])

      if tmdb_movie
        existing_content = Content.find_by(tmdb_id: tmdb_movie.id)

        if existing_content
          @content = existing_content
          Rails.logger.info("Content already exists with tmdb_id: #{@content.tmdb_id}")
        else
          director = tmdb_service.fetch_director(tmdb_movie.id)
          actors = tmdb_service.fetch_top_actors(tmdb_movie.id)

          @content = Content.new(
            id: tmdb_movie.id,
            title: tmdb_movie.title,
            release_year: tmdb_movie.release_date[0..3],
            description: tmdb_movie.overview,
            director: director,
            actors: actors.join(", "),
            poster_path: tmdb_movie.poster_path,
            tmdb_rating: tmdb_movie.vote_average,
            content_type: "movie"
          )

          tmdb_movie.genres.each do |genre|
            genre_record = Genre.find_or_create_by(name: genre.name)
            @content.genres << genre_record
          end

          Rails.logger.info("Fetched content but not saved: #{@content.inspect}")
        end
      else
        flash[:alert] = "Content not found."
        redirect_to contents_path and return
      end
    end

    # At this point, we are sure @content is not nil
    @reviews = @content.reviews.includes(:user).order(created_at: :desc)

    # Fetch backdrops for the movie
    if @content.tmdb_id
      backdrops = Tmdb::Movie.backdrops(@content.tmdb_id)
      @backdrop_path = backdrops.sample&.file_path # Get the file path of the first backdrop
      @related_movies = Tmdb::Movie.similar(@content.tmdb_id).results
    else
      @backdrop_path = nil
      @related_movies = []
    end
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
        actors: tmdb_service.fetch_top_actors(tmdb_movie.id).join(", "),
        genres: tmdb_movie.genres&.map(&:name) || []
      }
    end

    if @contents.empty?
      flash[:alert] = "No movies found for your query."
    end
  end
end
