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
  has_many :comments, dependent: :destroy
  has_many :user_challenges, dependent: :destroy
  has_many :user_badges
  has_many :badges, through: :user_badges
  has_many :watched_contents, dependent: :destroy
  has_many :contents, through: :watched_contents
  has_many :watch_parties
  has_many :messages
  has_many :discussion_users
  has_many :discussions, through: :discussion_users
  has_many :user_watch_party_participants
  has_many :created_watch_parties, class_name: "WatchParty", foreign_key: "user_id"
  # This defines the relationship with watch parties the user has joined
  has_many :user_watch_party_participants, dependent: :destroy
  has_many :joined_watch_parties, through: :user_watch_party_participants, source: :watch_party

  mount_uploader :avatar, AvatarUploader


  has_one_attached :avatar

  # Devise authentication
  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable

  validates :username, presence: true, uniqueness: true
  validates :name, presence: true

  def watched_genre_count(genre_id)
    watched_contents.joins(contents: :content_genres).where(content_genres: { genre_id: genre_id }).count
  end

  def watched_actor_count(actor_id)
    watched_contents.joins(contents: :contents_actors).where(contents_actors: { actor_id: actor_id }).count
  end

  def watched_director_count(director_id)
    watched_contents.joins(contents: :contents_directors).where(contents_directors: { director_id: director_id }).count
  end
end
