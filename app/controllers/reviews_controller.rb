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
      WatchedContent.find_or_create_by(user: current_user, content: @content)
      update_counters(@content)

      # Award badges for genres, actors, and directors
      UserBadge.check_and_award_badges(current_user, @content)

      respond_to do |format|
        format.html { redirect_to @content, notice: "Review was successfully created." }
        format.js
      end
    else
      respond_to do |format|
        format.html { render :new, status: :unprocessable_entity }
        format.js { render json: { errors: @review.errors.full_messages }, status: :unprocessable_entity }
      end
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
    params.require(:review).permit(:content, :rating, :comment, :content_id)
  end

  def set_review
    @review = Review.find(params[:id])
  end

  def set_content
    @content = Content.find(params[:content_id])
  end

  def update_counters(content)
    content.actors.each do |actor|
      puts "Before increment: #{actor.watch_count}"
      actor.increment!(:watch_count)
      puts "After increment: #{actor.watch_count}"
    end

    content.directors.each do |director|
      puts "Before increment: #{director.watch_count}"
      director.increment!(:watch_count)
      puts "After increment: #{director.watch_count}"
    end

    content.genres.each do |genre|
      puts "Before increment: #{genre.watch_count}"
      genre.increment!(:watch_count)
      puts "After increment: #{genre.watch_count}"
    end
  end
end
