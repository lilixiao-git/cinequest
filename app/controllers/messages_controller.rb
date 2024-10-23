class MessagesController < ApplicationController
  before_action :set_watch_party
  before_action :authenticate_user!, only: [ :create ]

# In your messages controller
def create
  @watch_party = WatchParty.find(params[:watch_party_id])
  @message = @watch_party.messages.build(message_params)
  @message.user = current_user # Set the current user as the message author

  if @message.save
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.append("chat-box", partial: "messages/message", locals: { message: @message })
      end
      format.html { redirect_to @watch_party } # Fallback for non-Turbo requests
    end
  else
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.replace("message-form", partial: "messages/form", locals: { watch_party: @watch_party, message: @message }) }
      format.html { redirect_to @watch_party, alert: "Message could not be sent." }
    end
  end
end

private

def message_params
  params.require(:message).permit(:body)
end





  private

  def set_watch_party
    @watch_party = WatchParty.find(params[:watch_party_id])
  end

  def message_params
    params.require(:message).permit(:body)
  end
end
