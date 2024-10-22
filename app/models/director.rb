class Director < ApplicationRecord
  has_many :directors_contents
  has_many :contents, through: :directors_contents

  def picture_url
    picture.present? ? "https://image.tmdb.org/t/p/w500#{picture}" : "default-director.png"
  end
end
