class DiscussionsController < ApplicationController
  before_action :authenticate_user!, excpet: [:index, :show]
  before_action :set_discussion, only: %i[show edit update destroy]
  before_action :correct_user, only: [:edit, :update, :destroy]

  def index
    @discussions = Discussion.all.order(created_at: :desc)
    @discussions = Discussion.includes(:comments, :users).all
    @new_discussions = Discussion.order(created_at: :desc).limit(3)
    @popular_discussions = Discussion.joins(:comments).group('discussions.id').order('count(comments.id) DESC').limit(3)
  end

  def show
    @comments = @discussion.comments.order(created_at: :desc)
    @comment = Comment.new
    @related_discussions = Discussion.where.not(id: @discussion.id).limit(10) || []
  end

  def new
    @discussion = Discussion.new
  end

  def create
    @discussion = current_user.discussions.build(discussion_params)
    if @discussion.save
      redirect_to @discussion, notice: 'Discussion was successfully created.'
    else
      render :new
    end
  end

  def edit
    @discussion = Discussion.find(params[:id])
  end

  def update
    if @discussion.update(discussion_params)
      redirect_to @discussion, notice: 'Discussion was successfully updated.'
    else
      render :edit
    end
  end

  def destroy
    @discussion.destroy
    redirect_to discussions_url, notice: 'Discussion was successfully destroyed.'
  end

  private

  def set_discussion
    @discussion = Discussion.find(params[:id])
  end

  def discussion_params
    params.require(:discussion).permit(:content_id, :user_id, :title, :body)
  end

  def correct_user
    @discussion = current_user.discussions.find_by(id: params[:id])
    redirect_to discussions_path, notice: "Not authorized to edit this discussion" if @discussion.nil?
  end

end
