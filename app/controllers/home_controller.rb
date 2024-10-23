class HomeController < ApplicationController
  def index
    @random_movies = Content.includes(:genres).where("tmdb_rating > ? AND tmdb_rating < ?", 7.9, 9.8).where.not(genres: { name: "Romance" }).order("RANDOM()").limit(50)
    @popular_movies = fetch_movies_from_tmdb(Tmdb::Movie.popular, 55) || []
    @upcoming_movies = fetch_movies_from_tmdb(Tmdb::Movie.upcoming, 200) || []
    Rails.logger.info("Random Movies with Genres: #{@random_movies.map { |m| [ m.title, m.genres.pluck(:name) ] }}")
    @random_movies.each do |movie|
      puts "#{movie.title}: #{movie.genres.map(&:name).join(', ')}"
    end

    random_movie_ids = @random_movies.map(&:id)

    @popular_movies.reject! { |movie| random_movie_ids.include?(movie.id) }
  end

  private

  def fetch_random_movies(sample_size = 30)
    Content.includes(:genres).order("RANDOM()").limit(sample_size)
  rescue StandardError => e
    Rails.logger.error("Error fetching random movies: #{e.message}")
    []
  end


  def fetch_movies_from_tmdb(tmdb_response, limit)
    return [] unless tmdb_response&.results.present?

    tmdb_response.results.first(limit).map do |tmdb_movie|
      movie = Content.find_or_initialize_by(tmdb_id: tmdb_movie.id)

      release_year = tmdb_movie.release_date[0..3] if tmdb_movie.release_date.present?

      movie.assign_attributes(
        title: tmdb_movie.title,
        release_year: release_year,
        description: tmdb_movie.overview,
        poster_path: tmdb_movie.poster_path,
        tmdb_rating: tmdb_movie.vote_average
      )

      movie.save if movie.new_record?

      movie
    end
  rescue StandardError => e
    Rails.logger.error("Error fetching movies from TMDB: #{e.message}")
    []
  end
end
