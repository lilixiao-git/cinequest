class Message < ApplicationRecord
  belongs_to :user
  belongs_to :watch_party
  validates :body, presence: true

  after_create_commit do
    broadcast_append_to watch_party, target: "chat-box"
  end
end
