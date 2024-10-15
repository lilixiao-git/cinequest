class CreateWatchlistItems < ActiveRecord::Migration[7.0]
  def change
    create_table :watchlist_items do |t|
      t.references :user, foreign_key: true
      t.references :content, foreign_key: true
      t.string :status
      t.integer :rating
      t.timestamps
    end
  end
end
