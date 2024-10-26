# app/channels/watch_party_channel.rb
module ApplicationCable
  class WatchPartyChannel < ActionCable::Channel::Base
    def subscribed
      stream_from "watch_party_#{params[:watch_party_id]}"
    end

    def unsubscribed
      # Any cleanup needed when channel is unsubscribed
    end

    def send_message(data)
      message = Message.new(
        body: data["body"],
        user_id: data["user_id"],
        watch_party_id: params[:watch_party_id]
      )

      if message.save
        ActionCable.server.broadcast("watch_party_#{params[:watch_party_id]}", {
          user_avatar: message.user.avatar.present? ? message.user.avatar.url : "default_avatar.png",
          user_name: message.user.username,
          timestamp: message.created_at.strftime("%B %d, %Y at %I:%M %p"),
          body: message.body
        })
      else
        Rails.logger.error("Message creation failed: #{message.errors.full_messages.join(', ')}")
        # Optionally, you could broadcast an error message back to the client if needed
      end
    end
  end
end
