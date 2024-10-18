class AddDirectorIdToContents < ActiveRecord::Migration[7.2]
  def change
    add_column :contents, :director_id, :integer
    add_column :contents, :director_name, :string
  end
end
