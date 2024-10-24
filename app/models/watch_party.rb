class WatchParty < ApplicationRecord
  belongs_to :content
  belongs_to :user

  # A watch party has many participants (users) through the user_watch_party_participants join table
  has_many :user_watch_party_participants, dependent: :destroy
  has_many :participants, through: :user_watch_party_participants, source: :user

  has_many :messages, dependent: :destroy

  validates :name, :description, :date, :content, :user, presence: true
  attr_accessor :backdrop_url


  def add_participant(user)
    unless participants.include?(user)
      user_watch_party_participants.create(user: user)
    end
  end


  private

  def set_defaults
    self.current_video_time ||= 0.0
    self.is_playing ||= false
  end
end
