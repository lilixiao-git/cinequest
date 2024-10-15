class CinetuneSession < ApplicationRecord
  belongs_to :user
  serialize :chosen_content_ids, Array
end
