class CommentsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_comment, only: [:destroy]
  before_action :correct_user, only: [:destroy]


  def create
    @discussion = Discussion.find(params[:discussion_id])
    # @comment = Comment.new(comment_params)
    @comment = @discussion.comments.build(comment_params)
    @comment.user = current_user

    if @comment.save
      redirect_to discussion_path(@comment.discussion_id), notice: 'Comment was successfully added.'
    else
      redirect_to discussion_path(@comment.discussion_id), alert: 'Unable to add comment.'
    end
  end

  def destroy
    @comment.destroy
    redirect_to discussion_path(@comment.discussion_id), notice: 'Comment was successfully deleted.'
  end

  private

  def set_comment
    @comment = Comment.find(params[:id])
  end

  def comment_params
    params.require(:comment).permit(:discussion_id, :user_id, :body)
  end

  def correct_user
    @comment = current_user.comments.find_by(id: params[:id])
    redirect_to discussion_path(@comment.discussion_id), notice: "Not authorized to delete this comment" if @comment.nil?
  end
end
