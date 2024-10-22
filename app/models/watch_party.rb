class WatchParty < ApplicationRecord
  belongs_to :content # Each watch party belongs to a specific content (movie)
  belongs_to :user    # Each watch party is created by a user (assuming Devise is used for authentication)

  validates :name, :description, :date, :content, :user, presence: true
  has_many :messages, dependent: :destroy

  private

  def set_defaults
    self.current_video_time ||= 0.0
    self.is_playing ||= false
  end
end
