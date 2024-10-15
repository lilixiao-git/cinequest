class FollowingsController < ApplicationController
  def create
    @following = Following.new(follower_id: current_user.id, followed_id: params[:followed_id])
    if @following.save
      redirect_to user_path(params[:followed_id]), notice: 'You are now following this user.'
    else
      redirect_to user_path(params[:followed_id]), alert: 'Unable to follow user.'
    end
  end

  def destroy
    @following = Following.find(params[:id])
    @following.destroy
    redirect_to user_path(@following.followed_id), notice: 'You are no longer following this user.'
  end
end
