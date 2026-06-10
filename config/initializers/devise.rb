require "devise/orm/active_record"

Devise.setup do |config|
  # The e-mail address which will be shown in Devise::Mailer
  config.mailer_sender = "please-change-me-at-config-initializers-devise@example.com"

  # Configure for Google OAuth2
  config.omniauth :google_oauth2, ENV["GOOGLE_CLIENT_ID"], ENV["GOOGLE_CLIENT_SECRET"], {
    scope: "email,profile,https://www.googleapis.com/auth/adwords",
    access_type: "offline",
    prompt: "consent"
  }
end
