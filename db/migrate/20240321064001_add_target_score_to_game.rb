class AddTargetScoreToGame < ActiveRecord::Migration[7.0]
  def change
    add_column :games, :target_score, :integer, default: 5
  end
end
