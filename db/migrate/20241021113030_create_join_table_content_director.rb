class CreateJoinTableContentDirector < ActiveRecord::Migration[7.2]
  def change
    create_join_table :contents, :directors do |t|
      t.index [ :content_id, :director_id ]
      t.index [ :director_id, :content_id ]

      t.foreign_key :contents
      t.foreign_key :directors
    end
  end
end
