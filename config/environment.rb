# Be sure to restart your server when you modify this file

# Uncomment below to force Rails into production mode when
# you don't control web/app server and can't set it the proper way
ENV['RAILS_ENV'] ||= 'production'

# Load the Rails application.
require_relative 'application'

# Initialize the Rails application.
Rails.application.initialize!

# General environment configurations
Rails.application.configure do
  # Timezone configuration
  config.time_zone = 'UTC'
  config.active_record.default_timezone = :utc

  # Session configuration
  config.session_store :cookie_store, key: '_lsd_session', expire_after: 30.days, secure: Rails.env.production?
  config.action_dispatch.cookies_same_site_protection = :lax

  # Ensure that a secret key is defined for cookie data integrity
  # Rails.application.credentials.secret_key_base || raise("Secret key base is missing. Ensure it's set in credentials or ENV.")

  # i18n configuration
  LOCALES_DIRECTORY = Rails.root.join('config', 'locales').to_s
  LOCALES_AVAILABLE = Dir["#{LOCALES_DIRECTORY}/*.{rb,yml}"].map do |locale_file|
    File.basename(locale_file, '.*')
  end.uniq.sort
  config.i18n.available_locales = LOCALES_AVAILABLE
  config.i18n.default_locale = :en
  config.i18n.fallbacks = [:en]

  # ActionMailer configuration for SMTP (SendGrid example)
  config.action_mailer.delivery_method = :smtp
  config.action_mailer.smtp_settings = {
    address: ENV.fetch('SMTP_ADDRESS', 'smtp.sendgrid.net'),
    port: Rails.env.development? ? ENV.fetch('SENDGRID_TLS_PORT', 587) : ENV.fetch('SENDGRID_SSL_PORT', 465),
    domain: ENV.fetch('DOMAIN_NAME', 'example.com'),
    authentication: :plain,
    user_name: ENV['SENDGRID_USERNAME'],
    password: ENV['SENDGRID_PASSWORD'],
    enable_starttls_auto: true
  }
  config.action_mailer.raise_delivery_errors = true
  ActionMailer::Base.default content_type: "text/html"


  # Logging
  config.log_level = :debug

  # Caching
  config.cache_store = :memory_store

  # Active Record schema format
  config.active_record.schema_format = :sql

  # Use database for sessions (optional, ensure to set up the session table with `rails db:migrate`)
  # config.session_store :active_record_store

  # Ensure all environments use the same logger level (default: production uses :info)
  # config.log_level = :info

  # Add additional load paths for your own custom dirs
  # config.autoload_paths += %W( #{Rails.root}/extras )
end
