require "google/ads/google_ads"
require "logger"

class GoogleAdsAssetService
  class ConfigurationError < StandardError; end

  def initialize(user:, asset_upload:)
    @user = user
    @asset_upload = asset_upload
    @customer_id = user.google_customer_id.presence || ENV["GOOGLE_CUSTOMER_ID"]
    validate_configuration!
  end

  def create_asset
    case @asset_upload.asset_type
    when "text"
      create_text_asset
    when "image"
      create_image_asset
    else
      { success: false, error: "Video asset creation is not supported in this MVP." }
    end
  rescue Google::Ads::GoogleAds::Errors::GoogleAdsError => e
    error_messages = e.failure.errors.map do |error|
      "#{error.error_code}: #{error.message}"
    end.join(", ")
    { success: false, error: error_messages }
  rescue StandardError => e
    { success: false, error: e.message }
  end

  private

  def validate_configuration!
    raise ConfigurationError, "Missing Google Ads customer ID. Set current_user.google_customer_id or GOOGLE_CUSTOMER_ID." if @customer_id.blank?
    raise ConfigurationError, "Missing refresh token. Sign in again with Google." if @user.refresh_token.blank?
    raise ConfigurationError, "Missing Google Ads developer token." if ENV["GOOGLE_DEVELOPER_TOKEN"].blank?
    raise ConfigurationError, "Missing Google OAuth client credentials." if ENV["GOOGLE_CLIENT_ID"].blank? || ENV["GOOGLE_CLIENT_SECRET"].blank?
  end

  def google_ads_client
    @google_ads_client ||= Google::Ads::GoogleAds::GoogleAdsClient.new do |config|
      config.client_id = ENV["GOOGLE_CLIENT_ID"]
      config.client_secret = ENV["GOOGLE_CLIENT_SECRET"]
      config.developer_token = ENV["GOOGLE_DEVELOPER_TOKEN"]
      config.refresh_token = @user.refresh_token
      config.login_customer_id = ENV["GOOGLE_LOGIN_CUSTOMER_ID"] if ENV["GOOGLE_LOGIN_CUSTOMER_ID"].present?
      config.logger = Logger.new($stdout)
      config.log_level = :info
    end
  end

  def create_text_asset
    text_content = @asset_upload.file.download
    text_content = text_content.force_encoding('UTF-8').scrub if text_content.valid_encoding?
    
    operation = google_ads_client.operation.create_resource.asset do |asset|
      asset.type = :TEXT
      asset.text_asset = google_ads_client.resource.text_asset do |text_asset|
        text_asset.text = text_content
      end
    end

    response = google_ads_client.service.asset.mutate_assets(
      customer_id: @customer_id,
      operations: [operation]
    )

    { success: true, resource_name: response.results.first.resource_name }
  end

  def create_image_asset
    image_data = nil
    @asset_upload.file.open do |file|
      image_data = file.read
    end

    operation = google_ads_client.operation.create_resource.asset do |asset|
      asset.name = @asset_upload.name
      asset.type = :IMAGE
      asset.image_asset = google_ads_client.resource.image_asset do |image_asset|
        image_asset.data = image_data
        image_asset.file_size = @asset_upload.file.byte_size
      end
    end

    response = google_ads_client.service.asset.mutate_assets(
      customer_id: @customer_id,
      operations: [operation]
    )

    { success: true, resource_name: response.results.first.resource_name }
  end
end