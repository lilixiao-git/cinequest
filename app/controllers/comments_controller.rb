class CommentsController < ApplicationController
  before_action :authenticate_user!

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

  private

  def comment_params
    params.require(:comment).permit(:discussion_id, :user_id, :body)
  end
end
