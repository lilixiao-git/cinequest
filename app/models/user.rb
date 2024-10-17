class User < ApplicationRecord
  has_many :watchlist_items, dependent: :destroy
  has_many :reviews, dependent: :destroy
  has_many :user_badges, dependent: :destroy
  has_many :followings, foreign_key: :follower_id, dependent: :destroy
  has_many :followers, through: :followings, source: :follower
  has_many :followed_users, through: :followings, source: :followed
  has_many :leaderboards, dependent: :destroy
  has_many :user_watch_parties, dependent: :destroy
  has_many :watch_parties, through: :user_watch_parties
  has_many :discussions, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :user_challenges, dependent: :destroy

  has_one_attached :avatar

  # Devise authentication
  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable

  validates :username, presence: true, uniqueness: true
  validates :name, presence: true
end
