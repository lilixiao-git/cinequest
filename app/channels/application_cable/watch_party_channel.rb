module ApplicationCable
  class WatchPartyChannel < ApplicationCable::Channel
    def subscribed
      # Subscribe to a unique channel for each watch party
      stream_from "watch_party_#{params[:id]}"
    end

    def unsubscribed
      # Any cleanup needed when channel is unsubscribed
    end

    def speak(data)
      # Handle the incoming chat message and broadcast it
      message = current_user.messages.create!(content: data['message'], watch_party_id: params[:id])
      ActionCable.server.broadcast("watch_party_#{params[:id]}", {
        message: message.content,
        user: message.user.name
      })
    end
  end
end
