class Actor < ApplicationRecord
  has_and_belongs_to_many :contents, join_table: "actors_contents"

  def picture_url
    picture.present? ? "https://image.tmdb.org/t/p/w500#{picture}" : "headshot-white.png"
  end
end
