class CreateWatchedContents < ActiveRecord::Migration[7.2]
  def change
    create_table :watched_contents do |t|
      t.references :user, null: false, foreign_key: true
      t.references :content, null: false, foreign_key: true

      t.timestamps
    end
  end
end
