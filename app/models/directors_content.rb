class DirectorsContent < ApplicationRecord
  belongs_to :content
  belongs_to :director
end
