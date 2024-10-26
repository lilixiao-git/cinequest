class MessagesController < ApplicationController
  before_action :set_watch_party
  before_action :authenticate_user!

  def create
    @message = @watch_party.messages.build(message_params)
    @message.user = current_user

    if @message.save
      Rails.logger.info "Broadcasting message: #{@message.body}" # Add this line for logging
      ActionCable.server.broadcast(
        "watch_party_#{@watch_party.id}",
        {
          user_avatar: @message.user.avatar.present? ? @message.user.avatar.url : asset_path('default_avatar.png'),
          user_name: @message.user.username,
          timestamp: @message.created_at.strftime("%B %d, %Y at %I:%M %p"),
          body: @message.body
        }
      )
      
      head :ok
    else
      Rails.logger.error "Message save failed: #{@message.errors.full_messages}" # Add this line for logging
      render json: { error: @message.errors.full_messages }, status: :unprocessable_entity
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