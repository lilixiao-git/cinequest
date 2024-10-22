class AddVideoUrlToWatchParties < ActiveRecord::Migration[7.2]
  def change
    add_column :watch_parties, :video_url, :string
  end
end
