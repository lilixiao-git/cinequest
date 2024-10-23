class ActorsController < ApplicationController
  def movies
    @actor = Actor.find(params[:id])
    @movies = @actor.contents.includes(:directors, :genres)

    if params[:release_year].present?
      if params[:release_year] == "before_2020"
        @movies = @movies.where("release_year < ?", 2020)
      else
        @movies = @movies.where(release_year: params[:release_year])
      end
    end

    if params[:tmdb_rating].present?
      @movies = @movies.where("tmdb_rating >= ?", params[:tmdb_rating])
    end

    if params[:search].present?
      @movies = @movies.where("title ILIKE ?", "%#{params[:search]}%")
    end

    @movies = @movies.page(params[:page]).per(20)
    Rails.logger.debug "Movies Loaded for Actor ID #{params[:id]}: #{@movies.pluck(:id)}"

    render "actors/movies"
  end
end
