class ChangeChosenContentIdsToIntegerArray < ActiveRecord::Migration[7.2]
  def change
    remove_column :cinetune_sessions, :chosen_content_ids, :integer
    add_column :cinetune_sessions, :chosen_content_ids, :integer, array: true, default: []
  end
end
