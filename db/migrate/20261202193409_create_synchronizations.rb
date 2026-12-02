class CreateSynchronizations < ActiveRecord::Migration[8.1]
  def change
    create_table :synchronizations do |t|
      t.references :user, null: true, foreign_key: true
      t.string :version
      t.string :status, null: false
      t.integer :created_count, null: false, default: 0
      t.integer :updated_count, null: false, default: 0
      t.integer :deactivated_count, null: false, default: 0
      t.integer :rejected_count, null: false, default: 0
      t.json :rejections, null: false, default: []
      t.text :error_message

      t.timestamps
    end
    add_check_constraint :synchronizations, "status IN ('success', 'unchanged', 'failed')", name: "synchronizations_status_valid"
  end
end
