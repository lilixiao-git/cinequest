class ContentsController < ApplicationController
  def index
    tmdb_service = TmdbService.new
    @movies = Content.all
  end
  def show
    @content = Content.find_by(id: params[:id])
    tmdb_service = TmdbService.new

    @actors = tmdb_service.fetch_top_actors(@content.tmdb_id)

    if @content.nil?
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

    @reviews = @content.reviews.includes(:user).order(created_at: :desc)

    if @content.tmdb_id
      backdrops = Tmdb::Movie.backdrops(@content.tmdb_id)
      @backdrop_path = backdrops.sample&.file_path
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

  def create
    Rails.logger.info("Params: #{params.inspect}")

    @content = Content.find_by(tmdb_id: content_params[:tmdb_id])

    unless @content
      tmdb_service = TmdbService.new
      begin
        tmdb_movie = tmdb_service.fetch_movie_by_id(content_params[:tmdb_id])

        if tmdb_movie
          director = tmdb_service.fetch_director(tmdb_movie.id)
          actors = tmdb_service.fetch_top_actors(tmdb_movie.id)

          # Convert actors array of hashes to a comma-separated string of actor names
          actor_names = actors.map { |actor| actor[:name] }.join(", ")

          @content = Content.new(
            tmdb_id: tmdb_movie.id,
            title: tmdb_movie.title,
            release_year: tmdb_movie.release_date[0..3],
            description: tmdb_movie.overview,
            director_id: director[:id],
            director_name: director[:name],
            director_pic: director[:picture],
            actors: actor_names,  # Store as comma-separated names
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
            render json: { error: 'Failed to save content.' }, status: :unprocessable_entity and return
          end
        else
          render json: { error: 'Movie not found.' }, status: :not_found and return
        end
      rescue Tmdb::Error => e
        Rails.logger.error("TMDB API Error: #{e.message}")
        render json: { error: "Failed to retrieve movie from TMDB." }, status: :bad_gateway and return
      end
    end

    render json: { show_url: content_path(@content) }, status: :created
  end



  private

  def content_params
    params.require(:content).permit(:tmdb_id, :title, :release_year, :description, :director, :actors, :poster_path, :tmdb_rating, :content_type)
  end
end
