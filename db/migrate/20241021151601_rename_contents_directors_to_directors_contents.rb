class RenameContentsDirectorsToDirectorsContents < ActiveRecord::Migration[6.0]
  def change
    rename_table :contents_directors, :directors_contents
  end
end
