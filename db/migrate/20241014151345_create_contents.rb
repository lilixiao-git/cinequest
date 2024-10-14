class CreateContents < ActiveRecord::Migration[7.2]
  def change
    create_table :contents do |t|
      t.integer :tmdb_id
      t.string :title
      t.text :description
      t.integer :release_year
      t.string :content_type
      t.string :poster_path

      t.timestamps
    end
    add_index :contents, :tmdb_id, unique: true
  end
end
