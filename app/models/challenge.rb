# app/models/challenge.rb
class Challenge < ApplicationRecord
  belongs_to :genre

  # Optional: Add validations
  validates :title, presence: true
  validates :description, presence: true
end
