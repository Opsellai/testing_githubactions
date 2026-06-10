class Users::OmniauthCallbacksController < Devise::OmniauthCallbacksController
  def google_oauth2
    auth = request.env["omniauth.auth"]
    @user = User.from_omniauth(auth)

    if @user.persisted?
      @user.update(
        refresh_token: auth.credentials.refresh_token || @user.refresh_token,
        access_token: auth.credentials.token,
        token_expires_at: auth.credentials.expires_at ? Time.at(auth.credentials.expires_at) : @user.token_expires_at
      )

      onboarding = UserOnboardingService.new(@user).determine_onboarding_status

      flash[:notice] = I18n.t("devise.omniauth_callbacks.success", kind: "Google")
      sign_in @user, event: :authentication

      case onboarding[:status]
      when :redirect_to_dashboard
        redirect_to root_path
      when :show_link_existing, :show_create_new
        redirect_to onboarding_path
      else
        redirect_to root_path 
      end
    else
      session["devise.google_oauth2_data"] = auth.except(:extra)
      redirect_to new_user_registration_url, alert: "There was a problem signing you in through Google."
    end
  end
end