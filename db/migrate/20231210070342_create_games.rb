class CreateGames < ActiveRecord::Migration[7.0]
  def change
    create_table :games do |t|
      t.integer :status
      t.integer :host_score, default: 0
      t.integer :guest_score, default: 0

      t.timestamps
    end

    add_reference :games, :host, foreign_key: { to_table: :users }
    add_reference :games, :guest, foreign_key: { to_table: :users }
  end
end
