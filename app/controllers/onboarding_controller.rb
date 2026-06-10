class OnboardingController < ApplicationController
  before_action :authenticate_user!
  before_action :redirect_if_onboarded, only: [:index]

  def index
  end

  def link_account
    result = UserOnboardingService.new(current_user).link_existing_account(params[:client_id])

    if result[:success]
      redirect_to dashboard_path, notice: "Account linked successfully!"
    else
      flash.now[:alert] = result[:error]
      render :index
    end
  end

  def create_under_user
    result = UserOnboardingService.new(current_user).provision_under_user_mcc(params[:manager_id])

    if result[:success]
      redirect_to dashboard_path, notice: "Account created successfully under your Manager ID!"
    else
      flash.now[:alert] = result[:error]
      render :index
    end
  end

  def create_under_mcc
    result = UserOnboardingService.new(current_user).provision_under_master_mcc

    if result[:success]
      redirect_to dashboard_path, notice: "Account created successfully under our platform!"
    else
      flash.now[:alert] = result[:error]
      render :index
    end
  end

  private

  def redirect_if_onboarded
    redirect_to dashboard_path if current_user.google_customer_id.present?
  end
end