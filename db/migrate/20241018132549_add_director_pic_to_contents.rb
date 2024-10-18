class AddDirectorPicToContents < ActiveRecord::Migration[7.2]
  def change
    add_column :contents, :director_pic, :string
  end
end
