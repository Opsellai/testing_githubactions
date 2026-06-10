# frozen_string_literal: true

class CreateAssetUploads < ActiveRecord::Migration[7.2]
  def change
    create_table :asset_uploads do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.integer :asset_type, null: false, default: 0
      t.integer :status, null: false, default: 0
      t.string :google_asset_resource_name
      t.text :error_message

      t.timestamps
    end
  end
end
