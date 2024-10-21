class AddWatchCountToActors < ActiveRecord::Migration[7.2]
  def change
    add_column :actors, :watch_count, :integer
  end
end
