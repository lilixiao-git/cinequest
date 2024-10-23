class GenresController < ApplicationController
  def movies
    @genre = Genre.find(params[:id])
    @movies = @genre.contents.includes(:directors, :actors).page(params[:page]).per(20)

    render "genres/movies"
  end
end
