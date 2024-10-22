class AddDescriptionToWatchParties < ActiveRecord::Migration[7.2]
  def change
    add_column :watch_parties, :description, :text
  end
end
