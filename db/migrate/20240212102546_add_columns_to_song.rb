class AddColumnsToSong < ActiveRecord::Migration[7.0]
  def change
    add_column :songs, :challenged, :boolean, default: false
    add_column :songs, :timer, :integer
  end
end
