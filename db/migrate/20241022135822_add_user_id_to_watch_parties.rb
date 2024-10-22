class AddUserIdToWatchParties < ActiveRecord::Migration[7.2]
  def change
    add_column :watch_parties, :user_id, :bigint
  end
end
