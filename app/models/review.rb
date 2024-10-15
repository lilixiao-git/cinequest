class Review < ApplicationRecord
  belongs_to :user
  belongs_to :content

  validates :rating, presence: true
  validates :comment, presence: true
end
