# Shared concern for initializing Google Ads API clients
# Eliminates duplicated client configuration across all services
module GoogleAdsClient
  extend ActiveSupport::Concern

  DEFAULT_CURRENCY = "INR"
  DEFAULT_TIMEZONE = "Asia/Kolkata"
  DEFAULT_TRACKING_TEMPLATE = "{lpurl}"

  # Initialize Google Ads client with user credentials
  def user_client(user)
    Google::Ads::GoogleAds::GoogleAdsClient.new do |config|
      config.client_id = ENV["GOOGLE_CLIENT_ID"]
      config.client_secret = ENV["GOOGLE_CLIENT_SECRET"]
      config.developer_token = ENV["GOOGLE_DEVELOPER_TOKEN"]
      config.refresh_token = user.refresh_token
      config.log_level = :warn
      # We intentionally omit login_customer_id here for standard users
    end
  end

  # Initialize Google Ads client with Master MCC credentials
  def master_client
    Google::Ads::GoogleAds::GoogleAdsClient.new do |config|
      config.client_id = ENV["GOOGLE_CLIENT_ID"]
      config.client_secret = ENV["GOOGLE_CLIENT_SECRET"]
      config.developer_token = ENV["GOOGLE_DEVELOPER_TOKEN"]
      
      # Using your exact .env variables
      config.refresh_token = ENV["GOOGLE_MASTER_REFRESH_TOKEN"] 
      config.login_customer_id = ENV["GOOGLE_LOGIN_CUSTOMER_ID"]
      
      config.log_level = :warn
    end
  end

  # Check if Master MCC credentials are configured
  def master_mcc_configured?
    ENV["GOOGLE_LOGIN_CUSTOMER_ID"].present? && ENV["GOOGLE_MASTER_REFRESH_TOKEN"].present?
  end

  # Extract customer ID from Google Ads resource name
  def extract_customer_id(resource_name)
    resource_name.split('/').last
  end
end