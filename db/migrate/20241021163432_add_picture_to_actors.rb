class AddPictureToActors < ActiveRecord::Migration[7.2]
  def change
    add_column :actors, :picture, :string
  end
end
