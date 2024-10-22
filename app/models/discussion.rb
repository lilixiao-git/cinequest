class Discussion <  ApplicationRecord
  belongs_to :user
  belongs_to :content, optional: true
  has_many :comments, dependent: :destroy
  has_many :discussion_users
  has_many :users, through: :discussion_users


  validates :title, presence: true
  validates :body, presence: true

end
