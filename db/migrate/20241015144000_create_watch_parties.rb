class CreateWatchParties < ActiveRecord::Migration[7.2]
  def change
    create_table :watch_parties do |t|
      t.timestamps
    end
  end
end
