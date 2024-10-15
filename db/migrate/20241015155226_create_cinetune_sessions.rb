class CreateCinetuneSessions < ActiveRecord::Migration[7.2]
  def change
    create_table :cinetune_sessions do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :chosen_content_ids
      t.integer :recommended_content_id
      t.boolean :completed

      t.timestamps
    end
  end
end
