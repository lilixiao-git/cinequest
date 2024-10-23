class ActorsController < ApplicationController
  def movies
    @actor = Actor.find(params[:id])
    @movies = @actor.contents.includes(:directors, :genres).page(params[:page]).per(20) # Fetch movies associated with the actor
    Rails.logger.debug "Movies Loaded for Actor ID #{params[:id]}: #{@movies.pluck(:id)}"

    render "actors/movies"
  end
end
