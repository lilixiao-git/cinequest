class ReviewsController < ApplicationController
  before_action :authenticate_user!, only: [ :create, :new ]
  before_action :set_content, only: [ :create ]
  before_action :set_review, only: %i[show edit update destroy]

  def index
    @reviews = Review.all
  end

  def show
    @review = Review.find(params[:id])
  end

  def new
    @review = Review.new
  end

  def create
    @review = @content.reviews.build(review_params)
    @review.user = current_user

    if @review.save
      respond_to do |format|
        format.html { redirect_to @content, notice: "Review was successfully created." }
        format.js   # This will look for create.js.erb
      end
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @review.update(review_params)
      redirect_to @review, notice: "Review was successfully updated."
    else
      render :edit
    end
  end

  def destroy
    @review.destroy
    redirect_to reviews_url, notice: "Review was successfully destroyed."
  end

  private

  def review_params
    params.require(:review).permit(:user_id, :content_id, :rating, :comment)
  end

  def set_review
    @review = Review.find(params[:id])
  end

  def set_content
    @content = Content.find(params[:content_id])
  end
  
end
