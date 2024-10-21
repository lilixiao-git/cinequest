class AddTmdbIdToGenres < ActiveRecord::Migration[7.2]
  def change
    add_column :genres, :tmdb_id, :integer
  end
end
