class CreateUserWatchPartyParticipants < ActiveRecord::Migration[7.0]
  def change
    create_table :user_watch_party_participants do |t|
      t.references :user, null: false, foreign_key: true
      t.references :watch_party, null: false, foreign_key: true

      t.timestamps
    end
  end
end
