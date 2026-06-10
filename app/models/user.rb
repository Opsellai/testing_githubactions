class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :omniauthable, omniauth_providers: [:google_oauth2]

  encrypts :refresh_token, :access_token
  has_many :asset_uploads, dependent: :destroy

  def self.from_omniauth(auth)
    where(provider: auth.provider, uid: auth.uid).first_or_create do |user|
      user.email = auth.info.email
      user.password = Devise.friendly_token[0, 20]
      user.refresh_token = auth.credentials.refresh_token
      user.access_token = auth.credentials.token
      user.token_expires_at = Time.at(auth.credentials.expires_at)
      # You might want to ask the user for their Google Ads Customer ID later
      # For now, we can leave it blank or prompt the user to enter it.
      user.google_customer_id = nil # Or a default value
    end
  end

  def refresh_google_token
    if token_expires_at.nil? || token_expires_at < Time.current
      # Implement token refresh logic here using the refresh_token
      # This will involve making a request to Google's OAuth2 API
      # and updating access_token and token_expires_at
      # For now, we'll assume the refresh_token is always valid for simplicity.
      true # Indicate success for now
    else
      true # Token is still valid
    end
  end
end
