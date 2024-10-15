class CreateDiscussions < ActiveRecord::Migration[7.0]
  def change
    create_table :discussions do |t|
      t.references :content, foreign_key: true
      t.references :user, foreign_key: true
      t.string :title
      t.text :body
      t.timestamps
    end
  end
end
