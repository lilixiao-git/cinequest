class Leaderboard < ApplicationRecord
  belongs_to :user

  validates :score, presence: true
  validates :rank, presence: true
end
