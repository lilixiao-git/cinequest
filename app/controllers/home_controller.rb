class HomeController < ApplicationController
  def index
    @random_movies = Content.includes(:genres).order("RANDOM()").limit(35)
    tmdb_service = TmdbService.new
    @popular_movies = fetch_movies_from_tmdb(Tmdb::Movie.popular, 35)
    @upcoming_movies = fetch_movies_from_tmdb(Tmdb::Movie.upcoming, 100)
  end
  private
  def fetch_movies_from_tmdb(tmdb_response, limit)
    return [] unless tmdb_response&.results.present?
    tmdb_response.results.first(limit).map do |tmdb_movie|
      movie = Content.find_or_initialize_by(tmdb_id: tmdb_movie.id)
      movie.title = tmdb_movie.title
      movie.release_year = tmdb_movie.release_date[0..3] if tmdb_movie.release_date.present?
      movie.description = tmdb_movie.overview
      movie.poster_path = tmdb_movie.poster_path
      movie.tmdb_rating = tmdb_movie.vote_average
      movie.save if movie.new_record?
      movie
    end
  end

  private

  def fetch_new_movies(movies, limit)
    return [] if movies.blank?

    return [] unless movies.is_a?(Array)

    movies.map do |movie_data|
      Rails.logger.debug("Movie Data: #{movie_data.inspect}")

      movie = Content.find_or_initialize_by(tmdb_id: movie_data.id)
    end.first(limit)
  end




  def set_poster_urls(movies)
    movies.each do |movie|
      movie.poster_url = "https://image.tmdb.org/t/p/w500#{movie.poster_path}" if movie.poster_path.present?
    end
  end
end
