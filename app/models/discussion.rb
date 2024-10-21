class Discussion <  ApplicationRecord
  belongs_to :user
  belongs_to :content, optional: true
  has_many :comments, dependent: :destroy

  validates :title, presence: true
  validates :body, presence: true

end
