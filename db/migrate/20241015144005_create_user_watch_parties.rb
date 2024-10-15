class CreateUserWatchParties < ActiveRecord::Migration[7.2]
  def change
    create_table :user_watch_parties do |t|
      t.timestamps
    end
  end
end
