class ActorsController < ApplicationController
  def movies
    @actor = Actor.find(params[:id])
    @movies = @actor.contents.includes(:directors, :genres) # Fetch movies associated with the actor
    render "actors/movies"
  end
end
