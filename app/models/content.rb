class Content < ApplicationRecord
  has_many :watchlist_items, dependent: :destroy
  has_many :content_genres, dependent: :destroy
  has_many :genres, through: :content_genres
  has_many :reviews, dependent: :destroy

  has_many :actors_contents, dependent: :destroy
  has_many :actors, through: :actors_contents

  has_many :directors_contents, dependent: :destroy
  has_many :directors, through: :directors_contents



  has_many :watched_contents
  has_many :users, through: :watched_contents
  has_many :watch_parties

  validates :tmdb_id, uniqueness: true, allow_nil: true
  validates :title, presence: true
  validates :content_type, presence: true, inclusion: { in: %w[movie show anime] }
  validates :release_year, numericality: { only_integer: true }, allow_nil: true
  has_one_attached :poster_image

  def poster_url
    return unless poster_path
    "https://image.tmdb.org/t/p/w500#{poster_path}"
  end

  def attach_poster_image
    return if poster_image.attached? || poster_path.blank?

    downloaded_image = URI.open(poster_url)
    poster_image.attach(io: downloaded_image, filename: "#{title}_poster.jpg", content_type: "image/jpeg")
  rescue OpenURI::HTTPError => e
    Rails.logger.error("Failed to attach poster image for #{title}: #{e.message}")
  end

  def display_actors
    actors.any? ? actors.pluck(:name).join(", ") : "Unknown Actors"
  end
end
