class CreateDailyCryptics < ActiveRecord::Migration[8.1]
  def change
    create_table :daily_cryptics do |t|
      t.date :day, null: false
      t.references :cryptic, null: false, foreign_key: true

      t.timestamps
    end
    add_index :daily_cryptics, :day, unique: true
  end
end
