class AddAdsProfileFieldsToUsers < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :has_ads_profile, :boolean, default: false
    add_column :users, :google_manager_id, :string
    add_column :users, :existing_client_ids, :text
  end
end