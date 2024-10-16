class ContentsController < ApplicationController
  def index
    @contents = Content.all
    tmdb_service = TmdbService.new
    @movies = tmdb_service.fetch_popular_movies
  end

  def show
    @content = Content.find_by(id: params[:id])

    if @content.nil?
      tmdb_service = TmdbService.new
      tmdb_movie = tmdb_service.fetch_movie_by_id(params[:id])

      if tmdb_movie
        director = tmdb_service.fetch_director(tmdb_movie.id)
        actors = tmdb_service.fetch_top_actors(tmdb_movie.id)

        @content = Content.new(
          title: tmdb_movie.title,
          release_year: tmdb_movie.release_date[0..3],
          description: tmdb_movie.overview,
          director: director,
          actors: actors.join(', '),
          poster_path: tmdb_movie.poster_path,
          tmdb_rating: tmdb_movie.vote_average
        )

        tmdb_movie.genres.each do |genre|
          genre_record = Genre.find_or_create_by(name: genre.name)
          @content.genres << genre_record
        end

        @content.save
      else
        flash[:alert] = "Content not found."
        redirect_to contents_path and return
      end
    end
  end

  def search
    @query = params[:query]
    @contents = TmdbService.new.fetch_movies_by_query(@query) || []
  end
end
