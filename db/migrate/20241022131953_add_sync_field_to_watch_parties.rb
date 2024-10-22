class AddSyncFieldToWatchParties < ActiveRecord::Migration[7.2]
  def change
    add_column :watch_parties, :current_video_time, :float, default: 0.0
    add_column :watch_parties, :is_playing, :boolean, default: false
  end
end
