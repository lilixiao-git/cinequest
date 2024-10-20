class HomeController < ApplicationController
  def index
    @random_movies = Content.includes(:genres).order("RANDOM()").limit(25)

    popular_movies_response = Tmdb::Movie.popular
    Rails.logger.debug("Popular Movies Response: #{popular_movies_response.inspect}")

    if popular_movies_response&.results.present?
      @popular_movies = fetch_new_movies(popular_movies_response.results, 25)
    else
      @popular_movies = []
      Rails.logger.warn("No popular movies found.")
    end

    upcoming_movies_response = Tmdb::Movie.upcoming
    Rails.logger.debug("Upcoming Movies Response: #{upcoming_movies_response.inspect}")

    if upcoming_movies_response&.results.present?
      @upcoming_movies = fetch_new_movies(upcoming_movies_response.results, 25)
    else
      @upcoming_movies = []
      Rails.logger.warn("No upcoming movies found.")
    end
  end




  private

  def fetch_new_movies(movies, limit)
    return [] if movies.blank?

    return [] unless movies.is_a?(Array)

    movies.map do |movie_data|
      Rails.logger.debug("Movie Data: #{movie_data.inspect}")

      movie = Content.find_or_initialize_by(tmdb_id: movie_data.id) do |m|
        m.title = movie_data.title
        m.release_date = movie_data.release_date
        m.poster_path = movie_data.poster_path
        m.overview = movie_data.overview
      end
      movie.save if movie.new_record?
      movie
    end.first(limit)
  end




  def set_poster_urls(movies)
    movies.each do |movie|
      movie.poster_url = "https://image.tmdb.org/t/p/w500#{movie.poster_path}" if movie.poster_path.present?
    end
  end
end
