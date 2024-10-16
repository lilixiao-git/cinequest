class AddDirectorAndActorsAndRatingToContent < ActiveRecord::Migration[7.2]
  def change
    add_column :contents, :director, :string
    add_column :contents, :actors, :text
    add_column :contents, :tmdb_rating, :decimal
  end
end
