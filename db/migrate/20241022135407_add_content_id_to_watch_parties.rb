class AddContentIdToWatchParties < ActiveRecord::Migration[7.2]
  def change
    add_column :watch_parties, :content_id, :bigint
  end
end
