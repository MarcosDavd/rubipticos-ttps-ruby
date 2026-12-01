class RenameEmailAddressToEmailAndAddRoleAndActive < ActiveRecord::Migration[8.1]
  def change
    rename_column :users, :email_address, :email
    rename_index :users, "index_users_on_email_address", "index_users_on_email"

    add_column :users, :role, :string, null: false, default: "score_editor"
    add_column :users, :active, :boolean, null: false, default: true
  end
end