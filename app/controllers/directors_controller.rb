class DirectorsController < ApplicationController
  def movies
    @director = Director.find(params[:id])
    @movies = @director.contents.includes(:actors, :genres).page(params[:page]).per(20) # Fetch movies associated with the director
    render "directors/movies"
  end
end
