class Message < ApplicationRecord
  belongs_to :user
  belongs_to :watch_party
  validates :body, presence: true
end
