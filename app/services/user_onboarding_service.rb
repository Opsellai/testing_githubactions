require "google/ads/google_ads"

class UserOnboardingService
  include GoogleAdsClient

  STATUS = {
    redirect_to_dashboard: :redirect_to_dashboard,
    show_link_existing: :show_link_existing,
    show_create_new: :show_create_new
  }.freeze

  def initialize(user)
    @user = user
  end

  def determine_onboarding_status
    return { status: STATUS[:redirect_to_dashboard] } if @user.google_customer_id.present?

    begin
      client = user_client(@user)
      response = client.service.customer.list_accessible_customers

      if response.resource_names.any?
        accounts = response.resource_names.map { |rn| extract_customer_id(rn) }
        @user.update!(existing_client_ids: accounts.to_json)
        { status: STATUS[:show_link_existing], available_accounts: accounts }
      else
        { status: STATUS[:show_create_new] }
      end
    rescue Google::Ads::GoogleAds::Errors::GoogleAdsError => e
      if e.failure.errors.any? { |err| err.error_code.authentication_error == :NOT_ADS_USER }
        { status: STATUS[:show_create_new] }
      else
        raise e
      end
    end
  end

  def link_existing_account(client_id)
    cleaned_id = client_id.to_s.gsub(/[^0-9]/, '')
    return { success: false, error: "Invalid ID format. Must be 10 digits." } unless cleaned_id.length == 10

    begin
      client = user_client(@user)
      
      query = "SELECT customer.id FROM customer LIMIT 1"
      client.service.google_ads.search(
        customer_id: cleaned_id, 
        query: query
      ).to_a 

      @user.update!(google_customer_id: cleaned_id)
      { success: true, customer_id: cleaned_id }
    rescue Google::Ads::GoogleAds::Errors::GoogleAdsError
      { success: false, error: "You do not have administrative access to this account ID." }
    end
  end

  def provision_under_user_mcc(manager_id)
    cleaned_manager_id = manager_id.to_s.gsub(/[^0-9]/, '')
    return { success: false, error: "Invalid Manager ID format. Must be 10 digits." } unless cleaned_manager_id.length == 10

    begin
      client = user_client(@user)
      new_customer = client.resource.customer do |customer|
        customer.descriptive_name = "AdAutomation Client - #{@user.email}"
        customer.currency_code = "INR"
        customer.time_zone = "Asia/Kolkata"
        customer.tracking_url_template = "{lpurl}"
      end

      response = client.service.customer.create_customer_client(
        customer_id: cleaned_manager_id,
        customer_client: new_customer
      )

      customer_id = extract_customer_id(response.resource_name)
      @user.update!(google_customer_id: customer_id)
      { success: true, customer_id: customer_id }
    rescue Google::Ads::GoogleAds::Errors::GoogleAdsError => e
      { success: false, error: "Failed to create account under your Manager ID. Make sure it is an active MCC." }
    end
  end

  def provision_under_master_mcc
    return { success: false, error: "Master MCC not configured" } unless master_mcc_configured?

    begin
      client = master_client
      new_customer = client.resource.customer do |customer|
        customer.descriptive_name = "AdAutomation Client - #{@user.email}"
        customer.currency_code = "INR"
        customer.time_zone = "Asia/Kolkata"
        customer.tracking_url_template = "{lpurl}"
      end

      response = client.service.customer.create_customer_client(
        customer_id: ENV["GOOGLE_LOGIN_CUSTOMER_ID"],
        customer_client: new_customer
      )

      customer_id = extract_customer_id(response.resource_name)
      @user.update!(google_customer_id: customer_id)
      { success: true, customer_id: customer_id }
    rescue Google::Ads::GoogleAds::Errors::GoogleAdsError => e
      { success: false, error: e.message }
    end
  end
end