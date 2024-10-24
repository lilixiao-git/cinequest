class Message < ApplicationRecord
  belongs_to :user
  belongs_to :watch_party
  validates :body, presence: true

def broadcast_message(message)
  ActionCable.server.broadcast("watch_party_#{message.watch_party_id}", {
    user_avatar: message.user.avatar.url,
    user_name: message.user.username,
    timestamp: message.created_at.strftime("%B %d, %Y at %I:%M %p"),
    body: message.body
  })
end
end
