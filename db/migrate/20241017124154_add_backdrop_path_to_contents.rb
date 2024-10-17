class AddBackdropPathToContents < ActiveRecord::Migration[7.2]
  def change
    add_column :contents, :backdrop_path, :string
  end
end
