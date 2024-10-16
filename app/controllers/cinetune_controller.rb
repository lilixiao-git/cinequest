class CinetuneController < ApplicationController
  before_action :set_session, only: [:index, :choose, :recommend]

  def index
    @movies = fetch_random_popular_movies(3)
  end

  def choose
    puts "Choose action triggered."
    chosen_movie_id = params[:movie_id].to_i

    if @cinetune_session.chosen_content_ids.include?(chosen_movie_id)
      flash[:alert] = "You've already selected this movie."
      return redirect_to cinetune_index_path
    end

    @cinetune_session.chosen_content_ids << chosen_movie_id
    @cinetune_session.save  # Ensure the session is saved

    puts "Updated chosen content IDs: #{@cinetune_session.chosen_content_ids.inspect}"

    # Proceed to recommendation only after exactly 5 movies
    if @cinetune_session.chosen_content_ids.size == 5
      puts "Reached maximum selection of 5 movies."
      return redirect_to recommend_cinetune_index_path
    else
      # Fetch new movies only if fewer than 5 have been selected
      puts "Fetching new movies, fewer than 5 selected."
      @movies = fetch_random_popular_movies(3)
      render :index
    end
  end

  def recommend
    chosen_movie_ids = @cinetune_session.chosen_content_ids

    if chosen_movie_ids.empty?
      flash[:alert] = "You haven't selected any movies yet."
      return redirect_to cinetune_index_path
    end

    # Attempt to fetch movie details for the chosen movies
    chosen_movies = tmdb_service.fetch_movies(chosen_movie_ids)

    if chosen_movies.nil? || chosen_movies.empty?
      flash[:alert] = "Could not fetch recommended movies. Please try again."
      return redirect_to cinetune_index_path
    end

    # Generate a recommendation based on the chosen movies
    @recommended_movie = generate_single_recommendation(chosen_movies)

    if @recommended_movie.nil?
      flash[:alert] = "Could not find a suitable recommendation."
      return redirect_to cinetune_index_path
    end

    # Clear out the session after generating a recommendation
    @cinetune_session.chosen_content_ids = []
    @cinetune_session.save

    render :recommend
  end

  private

  def set_session
    @cinetune_session = CinetuneSession.find_or_initialize_by(user: current_user)
    @cinetune_session.chosen_content_ids ||= []  # Ensure it's an array, not nil
    @cinetune_session.save  # Save the session in case it's new
    puts "Session initialized: #{@cinetune_session.inspect}"
  end

  def fetch_random_popular_movies(limit)
    tmdb_service = TmdbService.new
    random_page = rand(1..5)
    popular_movies = tmdb_service.fetch_popular_movies(random_page)

    popular_movies.sample(limit).map do |movie_data|
      {
        id: movie_data.id,
        title: movie_data.title,
        description: movie_data.overview,
        poster_path: movie_data.poster_path,
        release_year: movie_data.release_date&.split("-")&.first
      }
    end
  rescue StandardError => e
    Rails.logger.error("Failed to fetch popular movies: #{e.message}")
    []
  end

  def tmdb_service
    @tmdb_service ||= TmdbService.new  # Cache the service instance
  end

  def generate_single_recommendation(chosen_movies)
    tmdb_service = TmdbService.new
    chosen_genres = chosen_movies.flat_map(&:genre_ids).uniq

    # Fetch popular movies that match the chosen genres
    page = rand(1..5)
    popular_movies = tmdb_service.fetch_popular_movies(page)

    # Filter out movies that belong to the chosen genres and haven't been selected yet
    recommended_movies = popular_movies.reject do |movie|
      (movie.genre_ids & chosen_genres).empty? || chosen_movies.map(&:id).include?(movie.id)
    end

    return nil if recommended_movies.empty?

    # Randomly pick one of the recommended movies
    recommended_movie = recommended_movies.sample
    {
      id: recommended_movie.id,
      title: recommended_movie.title,
      overview: recommended_movie.overview,
      poster_path: recommended_movie.poster_path,
      release_year: recommended_movie.release_date&.split("-")&.first
    }
  end
end
