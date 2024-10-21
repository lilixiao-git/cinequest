class CreateJoinTableContentActor < ActiveRecord::Migration[7.2]
  def change
    create_join_table :contents, :actors do |t|
      t.index [ :content_id, :actor_id ]
      t.index [ :actor_id, :content_id ]

      t.foreign_key :contents
      t.foreign_key :actors
    end
  end
end
