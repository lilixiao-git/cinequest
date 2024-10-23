class ContentsController < ApplicationController
  before_action :set_tmdb_service, only: [ :show, :search, :create ]

  # GET /contents
  def index
    @movies = Content.all
  end

  # GET /contents/:id
  def show
    @content = Content.find_by(id: params[:id])

    if @content.nil?
      @content = fetch_and_create_content_from_tmdb(params[:id])
      return render json: { error: "Content not found." }, status: :not_found if @content.nil?
    else
      fetch_missing_associations(@content)
    end

    if user_signed_in?
      # Check if @content is still nil before accessing its id
      @watchlist_item = WatchlistItem.find_by(user_id: current_user.id, content_id: @content.id)
    end

    @reviews = @content.reviews.includes(:user).order(created_at: :desc)
    @backdrop_path = fetch_backdrops(@content.tmdb_id) if @content.tmdb_id
    @related_movies = fetch_similar_movies(@content.tmdb_id) if @content.tmdb_id

    @actors = @content.actors
    @directors = @content.directors

    # After retrieving the directors and actors
    @directors = @content.directors
    @actors = @content.actors

    # Collect movies for each director (limit to 10 per director)
    @director_movies = @directors.flat_map do |director|
      director.contents.includes(:directors, :genres).limit(10)
    end.uniq.first(10) # Limit total directors' movies to 10

    # Collect movies for each actor (limit to 10 per actor)
    @actor_movies = @actors.flat_map do |actor|
      actor.contents.includes(:directors, :genres).limit(10)
    end.uniq.first(10) # Limit total actors' movies to 10


@watched_films_count = {}

    watched_contents = WatchedContent.where(user: current_user).includes(content: [ :actors, :directors ])

    @actors.each do |actor|
      @watched_films_count[actor.id] = watched_contents.joins(content: :actors)
                                                       .where(actors: { id: actor.id })
                                                       .count
    end

    @directors.each do |director|
      @watched_films_count[director.id] = watched_contents.joins(content: :directors)
                                                          .where(directors: { id: director.id })
                                                          .count
    end
  end



  # POST /contents
  def create
    @content = Content.find_by(tmdb_id: content_params[:tmdb_id])

    unless @content
      @content = fetch_and_create_content_from_tmdb(content_params[:tmdb_id])
      return render json: { error: "Movie not found." }, status: :not_found if @content.nil?
    end

    render json: { show_url: content_path(@content) }, status: :created
  end

  # GET /search
  def search
    @query = params[:query]
    tmdb_movies = @tmdb_service.fetch_movies_by_query(@query) || []

    @contents = tmdb_movies.map do |tmdb_movie|
      {
        id: tmdb_movie.id,
        title: tmdb_movie.title,
        release_year: tmdb_movie.release_date[0..3].to_i,
        description: tmdb_movie.overview,
        poster_path: tmdb_movie.poster_path,
        tmdb_rating: tmdb_movie.vote_average,
        director: @tmdb_service.fetch_director(tmdb_movie.id),
        actors: @tmdb_service.fetch_top_actors(tmdb_movie.id).join(", "),
        genres: tmdb_movie.genres&.map(&:name) || []
      }
    end

    flash[:alert] = "No movies found for your query." if @contents.empty?
  end

  private

  # Helper method to initialize the TMDB service
  def set_tmdb_service
    @tmdb_service = TmdbService.new
  end

  # Method to fetch content from TMDB and create a new Content record
  def fetch_and_create_content_from_tmdb(tmdb_id)
    tmdb_movie = @tmdb_service.fetch_movie_by_id(tmdb_id)

    return nil unless tmdb_movie

    # Check if the content already exists to avoid duplicate creation
    existing_content = Content.find_by(tmdb_id: tmdb_movie.id)
    return existing_content if existing_content

    @content = Content.new(
      tmdb_id: tmdb_movie.id,
      title: tmdb_movie.title,
      release_year: tmdb_movie.release_date[0..3],
      description: tmdb_movie.overview,
      poster_path: tmdb_movie.poster_path,
      tmdb_rating: tmdb_movie.vote_average,
      content_type: "movie"
    )

# In fetch_and_create_content_from_tmdb method
if (director = @tmdb_service.fetch_director(tmdb_movie.id)).present?
  director_record = Director.find_or_create_by(name: director[:name]) do |d|
    d.picture = director[:picture] # Store the director's image URL during creation
  end
  # Associate the director with the content
  @content.directors << director_record unless @content.directors.include?(director_record)
end



    # Find or create actors and associate with content
    @tmdb_service.fetch_top_actors(tmdb_movie.id).each do |actor|
      actor_record = Actor.find_or_create_by(name: actor[:name])
      actor_record.picture = actor[:picture] # Store the actor's image URL if you have a column for it
      @content.actors << actor_record unless @content.actors.include?(actor_record)
    end

    # Find or create genres and associate with content
    tmdb_movie.genres.each do |genre|
      genre_record = Genre.find_or_create_by(name: genre.name)
      @content.genres << genre_record unless @content.genres.include?(genre_record)
    end

    if @content.save
      Rails.logger.info("New content saved: #{@content.inspect}")
      @content
    else
      Rails.logger.error("Failed to save content: #{@content.errors.full_messages}")
      nil
    end
  end


  # Fetch missing associations (actors, directors, genres) for an existing content
  def fetch_missing_associations(content)
    # For Actors
    if content.actors.blank?
      @tmdb_service.fetch_top_actors(content.tmdb_id).each do |actor|
        actor_record = Actor.find_or_create_by(name: actor[:name])
        content.actors << actor_record unless content.actors.include?(actor_record)
      end
    end

    # For Director
    if content.director.blank?
      if (director = @tmdb_service.fetch_director(content.tmdb_id)).present?
        director_record = Director.find_or_create_by(name: director[:name])
        content.director = director_record
      end
    end

    # For Genres
    if content.genres.blank?
      tmdb_movie = @tmdb_service.fetch_movie_by_id(content.tmdb_id)
      tmdb_movie.genres.each do |genre|
        genre_record = Genre.find_or_create_by(name: genre.name)
        content.genres << genre_record unless content.genres.include?(genre_record)
      end
    end

    content.save if content.changed?
  end

  # Helper method to fetch backdrops for a movie
  def fetch_backdrops(tmdb_id)
    backdrops = Tmdb::Movie.backdrops(tmdb_id)
    backdrops.sample&.file_path
  end

  # Helper method to fetch similar movies for a movie
  def fetch_similar_movies(tmdb_id)
    Tmdb::Movie.similar(tmdb_id).results
  end

  # Strong parameters
  def content_params
    params.require(:content).permit(:tmdb_id, :title, :release_year, :description, :poster_path, :tmdb_rating, :content_type)
  end
end
