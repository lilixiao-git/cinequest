class Badge < ApplicationRecord
  has_many :user_badges, dependent: :destroy

  validates :name, presence: true, uniqueness: true
  validates :description, presence: true
end
