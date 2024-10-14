class ContentGenre < ApplicationRecord
  belongs_to :content
  belongs_to :genre

  validates :content_id, uniqueness: { scope: :genre_id, message: "has already been associated with this genre" }
end
