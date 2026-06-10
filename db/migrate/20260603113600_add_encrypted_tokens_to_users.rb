class AddEncryptedTokensToUsers < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :encrypted_refresh_token, :string
    add_column :users, :encrypted_access_token, :string
  end
end