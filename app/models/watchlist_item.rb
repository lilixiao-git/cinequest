class WatchlistItem < ApplicationRecord
  belongs_to :user
  belongs_to :content

  
  validates :status, presence: true
  validates :rating, numericality: { only_integer: true, allow_nil: true }
end
