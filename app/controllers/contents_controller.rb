class ContentsController < ApplicationController
  def index
    @contents = Content.includes(:genres).all
  end

  def show
    @content = Content.includes(:genres).find(params[:id])
  end

  def search
    query = params[:query]
    @contents = Content.includes(:genres).where("title ILIKE ?", "%#{query}%")
  end
end
