class AddPictureToDirectors < ActiveRecord::Migration[7.2]
  def change
    add_column :directors, :picture, :string
  end
end
