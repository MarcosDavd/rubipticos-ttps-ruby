class CreatePlayers < ActiveRecord::Migration[8.1]
  def change
    create_table :players do |t|
      t.string :name, null: false, limit: 20
      t.string :token, null: false
      t.boolean :blocked, null: false, default: false
      t.integer :current_streak, null: false, default: 0
      t.integer :best_streak, null: false, default: 0
      t.date :last_played_on

      t.timestamps
    end
    add_index :players, :token, unique: true
    add_index :players, "lower(name)", unique: true, name: "index_players_on_lower_name"
    add_check_constraint :players, "current_streak >= 0 AND best_streak >= current_streak", name: "players_streaks_valid"
  end
end
