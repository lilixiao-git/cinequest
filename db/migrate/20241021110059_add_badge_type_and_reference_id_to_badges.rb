class AddBadgeTypeAndReferenceIdToBadges < ActiveRecord::Migration[7.2]
  def change
    add_column :badges, :badge_type, :string
    add_column :badges, :reference_id, :integer
  end
end
