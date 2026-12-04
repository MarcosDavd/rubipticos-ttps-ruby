class CreateCryptics < ActiveRecord::Migration[8.1]
  def change
    create_table :cryptics do |t|
      t.string :source_id, null: false
      t.text :clue, null: false
      t.string :enumeration, null: false
      t.string :answer, null: false
      t.json :definitions, null: false, default: []
      t.json :indicators, null: false, default: []
      t.json :material, null: false, default: []
      t.references :cryptic_type, null: false, foreign_key: true
      t.references :difficulty, null: false, foreign_key: true, index: false
      t.text :hint
      t.text :explanation
      t.string :author
      t.boolean :active, null: false, default: true
      t.boolean :daily_eligible, null: false, default: false

      t.timestamps
    end
    add_index :cryptics, :source_id, unique: true
    add_index :cryptics, [ :difficulty_id, :active ]
  end
end
