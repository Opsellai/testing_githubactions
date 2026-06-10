class DashboardController < ApplicationController
  before_action :authenticate_user!
  
  # ADDED: The bouncer that checks if they finished onboarding
  before_action :require_onboarding 

  def index
    @client_ids = if current_user.existing_client_ids.present?
      JSON.parse(current_user.existing_client_ids)
    else
      []
    end
  end

  # Create client account under user's own manager account
  def create_user_client
    service = UserClientAccountService.new(current_user)
    result = service.execute

    if result[:success]
      redirect_to dashboard_path, notice: "New client account created successfully: #{result[:customer_id]}"
    else
      redirect_to dashboard_path, alert: "Failed to create account: #{result[:error]}"
    end
  end

  # Create client account under our Master MCC
  def create_mcc_client
    service = MasterMccClientService.new(current_user)
    result = service.execute

    if result[:success]
      redirect_to dashboard_path, notice: "New client account created successfully under our platform: #{result[:customer_id]}"
    else
      redirect_to dashboard_path, alert: "Failed to create account: #{result[:error]}"
    end
  end

  private

  # ADDED: The logic for the bouncer
  def require_onboarding
    # If the user has no linked customer ID, kick them back to the onboarding screen!
    if current_user.google_customer_id.blank?
      redirect_to onboarding_link_path, alert: "Please link or create a Google Ads account to access your dashboard."
    end
  end
end