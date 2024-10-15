class UserWatchPartiesController < ApplicationController
  def create
    @user_watch_party = UserWatchParty.new(user_id: current_user.id, watch_party_id: params[:watch_party_id])
    if @user_watch_party.save
      redirect_to watch_party_path(params[:watch_party_id]), notice: 'You have joined the watch party.'
    else
      redirect_to watch_party_path(params[:watch_party_id]), alert: 'Unable to join the watch party.'
    end
  end
end
