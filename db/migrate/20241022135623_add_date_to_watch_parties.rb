class AddDateToWatchParties < ActiveRecord::Migration[7.2]
  def change
    add_column :watch_parties, :date, :datetime
  end
end
