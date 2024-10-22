class GenresController < ApplicationController
  def movies
    @genre = Genre.find(params[:id])
    @movies = @genre.contents.includes(:directors, :actors) # Fetch contents associated with the genre
    render "genres/movies"
  end
end
