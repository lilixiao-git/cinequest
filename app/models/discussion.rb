class Discussion <  ApplicationRecord
  belongs_to :user
  belongs_to :content, optional: true
  has_many :comments, dependent: :destroy
  has_many :users, through: :comments

  validates :title, presence: true
  validates :body, presence: true

end
