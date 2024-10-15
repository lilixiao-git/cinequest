class ContentsController < ApplicationController
  def index
    @contents = Content.includes(:genres).all
  end

  def show
    @content = Content.includes(:genres).find(params[:id])
  end

  def search
    query = params[:query]

    if query.present?
      @movies = TmdbService.new.fetch_movies_by_query(query)

      if @movies.empty?
        flash[:alert] = "No movies found for '#{query}'."
      end
    else
      flash[:alert] = "Please enter a search term."
    end

    render :index
  end
end
