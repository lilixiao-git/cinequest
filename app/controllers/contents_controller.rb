class ContentsController < ApplicationController
  def index
    @contents = Content.includes(:genres).all
  end

  def show
    @content = Content.find(params[:id])
  end
end
