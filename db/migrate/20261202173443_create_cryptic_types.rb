class CreateCrypticTypes < ActiveRecord::Migration[8.1]
  def change
    create_table :cryptic_types do |t|
      t.string :code, null: false
      t.string :name, null: false
      t.integer :points, null: false, default: 100

      t.timestamps
    end
    add_index :cryptic_types, :code, unique: true
    add_check_constraint :cryptic_types,  "points BETWEEN 10 AND 1000", name: "cryptic_types_points_range"
  end
end
