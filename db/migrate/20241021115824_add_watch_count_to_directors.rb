class AddWatchCountToDirectors < ActiveRecord::Migration[7.2]
  def change
    add_column :directors, :watch_count, :integer
  end
end
