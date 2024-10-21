class Director < ApplicationRecord
  has_and_belongs_to_many :contents, join_table: "contents_directors"

  def picture_url
    picture.present? ? "https://image.tmdb.org/t/p/w500#{picture}" : "default-director.png"
  end
end
