class Genre < ApplicationRecord
  has_many :content_genres, dependent: :destroy
  has_many :contents, through: :content_genres

  validates :name, presence: true, uniqueness: true
end
