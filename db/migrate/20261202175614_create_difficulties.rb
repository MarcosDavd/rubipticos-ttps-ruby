class CreateDifficulties < ActiveRecord::Migration[8.1]
  def change
    create_table :difficulties do |t|
      t.string :code, null: false
      t.string :name, null: false
      t.decimal :multiplier, precision: 3, scale: 2, null: false
      t.integer :reference_seconds, null: false

      t.timestamps
    end
    add_index :difficulties, :code, unique: true
    add_check_constraint :difficulties, "multiplier > 0 AND multiplier <= 5", name: "difficulties_multiplier_range"
    add_check_constraint :difficulties, "reference_seconds > 0", name: "difficulties_reference_seconds_positive"
  end
end
