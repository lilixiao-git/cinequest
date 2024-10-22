class MessagesController < ApplicationController
  before_action :set_watch_party

  def create
    @message = @watch_party.messages.build(message_params)
    @message.user = current_user # Assuming Devise is used for authentication

    if @message.save
      redirect_to watch_party_path(@watch_party)
    else
      redirect_to watch_party_path(@watch_party), alert: 'Message not sent!'
    end
  end

  private

  def set_watch_party
    @watch_party = WatchParty.find(params[:watch_party_id])
  end

  def message_params
    params.require(:message).permit(:body)
  end
end
