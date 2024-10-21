class CreateActors < ActiveRecord::Migration[7.2]
  def change
    create_table :actors do |t|
      t.string :name

      t.timestamps
    end
  end
end
