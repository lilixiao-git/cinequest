class AddNameToWatchParties < ActiveRecord::Migration[7.2]
  def change
    add_column :watch_parties, :name, :string
  end
end
