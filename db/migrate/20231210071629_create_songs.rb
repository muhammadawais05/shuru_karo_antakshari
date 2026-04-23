class CreateSongs < ActiveRecord::Migration[7.0]
  def change
    create_table :songs do |t|
      t.timestamps
    end

    add_reference :songs, :game, foreign_key: true
    add_reference :songs, :sender, foreign_key: { to_table: :users }
  end
end
