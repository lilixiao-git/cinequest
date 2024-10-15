class CinetuneController < ApplicationController
  before_action :set_session, only: [ :index, :choose, :recommend ]

  def index
    @movies = fetch_random_popular_movies(3)
  end

  def choose
    chosen_movie_id = params[:movie_id].to_i

    if @cinetune_session.chosen_content_ids.include?(chosen_movie_id)
      flash[:alert] = "You've already selected this movie."
      return redirect_to cinetune_index_path
    end

    @cinetune_session.chosen_content_ids << chosen_movie_id
    @cinetune_session.save  # Save the updated session

    if @cinetune_session.chosen_content_ids.size < 5
      @movies = fetch_random_popular_movies(3)
      render :index
    else
      redirect_to recommend_cinetune_index_path
    end
  end

  def recommend
    recommended_movie = generate_recommendation(@cinetune_session.chosen_content_ids)

    if recommended_movie
      @cinetune_session.update(recommended_content_id: recommended_movie[:id], completed: true)
      @recommended_movie = recommended_movie
    else
      flash[:alert] = "No recommendations available."
      redirect_to cinetune_index_path
    end
  end

  private

  def set_session
    @cinetune_session = CinetuneSession.find_or_initialize_by(user: current_user)
    # Ensure chosen_content_ids is initialized to an empty array if it's a new session
    @cinetune_session.chosen_content_ids ||= []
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

  def generate_recommendation(chosen_movie_ids)
    tmdb_service = TmdbService.new
    page = rand(1..5)
    popular_movies = tmdb_service.fetch_popular_movies(page)

    recommended_movies = popular_movies.reject { |movie| chosen_movie_ids.include?(movie.id) }

    return nil if recommended_movies.empty?

    recommended_movie = recommended_movies.sample
    {
      id: recommended_movie.id,
      title: recommended_movie.title,
      description: recommended_movie.overview,
      poster_path: recommended_movie.poster_path,
      release_year: recommended_movie.release_date&.split("-")&.first
    }
  rescue StandardError => e
    Rails.logger.error("Failed to generate recommendation: #{e.message}")
    nil
  end
end
