class CinetuneController < ApplicationController
  before_action :set_session, only: [ :index, :choose, :recommend ]

  def index
    @movies = fetch_random_popular_movies(3)
  end

  def choose
    puts "Choose action triggered."  # Check if this action is hit
    chosen_movie_id = params[:movie_id].to_i
    puts "Chosen movie ID: #{chosen_movie_id}"  # Log the chosen movie ID

    # Print the current chosen movie IDs for debugging
    puts "Current chosen content IDs: #{@cinetune_session.chosen_content_ids.inspect}"

    if @cinetune_session.chosen_content_ids.include?(chosen_movie_id)
      flash[:alert] = "You've already selected this movie."
      return redirect_to cinetune_index_path
    end

    @cinetune_session.chosen_content_ids << chosen_movie_id
    puts "Added movie ID: #{chosen_movie_id}"  # Log the added movie ID
    puts "Updated chosen content IDs: #{@cinetune_session.chosen_content_ids.inspect}"  # Log updated IDs
    @cinetune_session.save  # Save the updated session

    if @cinetune_session.chosen_content_ids.size < 5
      puts "Fetching new movies..."  # Log fetching new movies
      @movies = fetch_random_popular_movies(3)  # Fetch new movies
      render :index
    else
      puts "Reached maximum selection of 5 movies."  # Log when max is reached
      redirect_to recommend_cinetune_index_path  # Redirect to recommendations
    end
  end

  def recommend
    chosen_movie_ids = @cinetune_session.chosen_content_ids

    # Attempt to fetch movie details for the chosen movies
    chosen_movies = tmdb_service.fetch_movies(chosen_movie_ids)

    if chosen_movies.nil? || chosen_movies.empty?
      flash[:alert] = "Could not fetch recommended movies. Please try again."
      redirect_to cinetune_index_path and return
    end

    # Generate a recommendation based on the chosen movies
    @recommended_movie = generate_single_recommendation(chosen_movies)

    if @recommended_movie.nil?
      flash[:alert] = "Could not find a suitable recommendation."
      redirect_to cinetune_index_path and return
    end
    @cinetune_session.chosen_content_ids ||= []

    render :recommend
  end

  private

  def set_session
    @cinetune_session = CinetuneSession.find_or_initialize_by(user: current_user)
    @cinetune_session.chosen_content_ids ||= []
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
end

def generate_single_recommendation(chosen_movies)
  tmdb_service = TmdbService.new
  chosen_genres = chosen_movies.flat_map(&:genre_ids).uniq

  # Fetch popular movies that match the chosen genres
  page = rand(1..5)
  popular_movies = tmdb_service.fetch_popular_movies(page)

  # Filter out movies that belong to the chosen genres and haven't been selected yet
  recommended_movies = popular_movies.select do |movie|
    (movie.genre_ids & chosen_genres).any? && !chosen_movies.map(&:id).include?(movie.id)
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
