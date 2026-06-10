# frozen_string_literal: true

class AddDeviseToUsers < ActiveRecord::Migration[7.2]
  def self.up
    change_table :users do |t|
      # Add Devise fields only if they don't exist
      unless column_exists?(:users, :email)
        ## Database authenticatable
        t.string :email,              null: false, default: ""
        t.string :encrypted_password, null: false, default: ""

        ## Recoverable
        t.string   :reset_password_token
        t.datetime :reset_password_sent_at

        ## Rememberable
        t.datetime :remember_created_at

        add_index :users, :email,                unique: true
        add_index :users, :reset_password_token, unique: true
      end

      # Add Google Ads OAuth-related fields only if they don't exist
      unless column_exists?(:users, :refresh_token)
        t.string :refresh_token
      end
      unless column_exists?(:users, :access_token)
        t.string :access_token
      end
      unless column_exists?(:users, :token_expires_at)
        t.datetime :token_expires_at
      end
      unless column_exists?(:users, :google_customer_id)
        t.string :google_customer_id
      end
    end
  end

  def self.down
    change_table :users do |t|
      # Remove Google Ads OAuth-related fields
      if column_exists?(:users, :refresh_token)
        t.remove :refresh_token
      end
      if column_exists?(:users, :access_token)
        t.remove :access_token
      end
      if column_exists?(:users, :token_expires_at)
        t.remove :token_expires_at
      end
      if column_exists?(:users, :google_customer_id)
        t.remove :google_customer_id
      end

      # If Devise fields were added by this migration, remove them.
      if column_exists?(:users, :email)
        remove_index :users, :email if index_exists?(:users, :email)
        remove_index :users, :reset_password_token if index_exists?(:users, :reset_password_token)

        t.remove :email
        t.remove :encrypted_password
        t.remove :reset_password_token
        t.remove :reset_password_sent_at
        t.remove :remember_created_at
      end
    end
  end
end
