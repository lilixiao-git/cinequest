class AddWatchCountToGenres < ActiveRecord::Migration[7.2]
  def change
    add_column :genres, :watch_count, :integer
  end
end
