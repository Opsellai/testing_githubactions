class ApplicationController < ActionController::Base
  allow_browser versions: :modern
  
  before_action :require_onboarding, unless: :skip_onboarding_check?

  protected

  def require_onboarding
    if user_signed_in? && current_user.google_customer_id.blank?
      redirect_to onboarding_path
    end
  end

  def skip_onboarding_check?
    devise_controller? || controller_name == 'onboarding'
  end

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:email, :password, :password_confirmation])
    devise_parameter_sanitizer.permit(:account_update, keys: [:email, :password, :password_confirmation, :current_password])
  end
end