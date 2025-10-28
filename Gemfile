# Source for Gems
source "https://rubygems.org"

# Core Rails Gem
gem "rails", "~> 8.0.2"

# Database
gem "mysql2", ">= 0.5.4" # MySQL database adapter

# Asset Pipeline
gem "propshaft" # Modern asset pipeline for Rails [https://github.com/rails/propshaft]

# Pagination
gem "will_paginate" # Pagination gem

# Authentication and Authorization
gem "devise" # Authentication framework
gem "devise-encryptable" # Encryption support for Devise
gem "cancancan" # Authorization library

# JavaScript and Hotwire
gem "importmap-rails" # JavaScript with ESM import maps
gem "turbo-rails" # SPA-like page accelerator
gem "stimulus-rails" # Modest JavaScript framework for Hotwire

# For active admin
gem "activeadmin", "~> 3.3"


# For assets
gem 'dartsass-rails'
gem "tailwindcss-rails", "~> 4.4.0"

# JSON API Builder
gem "jbuilder" # Build JSON APIs with ease

# Platform-specific Gem
gem "tzinfo-data", platforms: [ :windows, :jruby ] # Timezone data for Windows

# Solid Suite (Database-backed cache, queue, and cable)
gem "solid_cache" # Database-backed caching
gem "solid_queue" # Database-backed Active Job adapter
gem "solid_cable" # Database-backed Action Cable

# Deployment
gem "kamal", require: false # Docker container deployment tool [https://kamal-deploy.org]

# Puma Enhancements
gem "thruster", require: false # Add HTTP asset caching/compression and X-Sendfile acceleration to Puma

# Utilities
gem "bcrypt" # Secure password hashing
gem "paranoia" # Soft-delete functionality
gem "addressable" # URL handling and parsing
gem "awesome_nested_set" # Tree structures
gem "acts_as_list" # Managing ordered lists
gem "acts_as_commentable_with_threading" # Threaded comments
gem "image_processing" # Image manipulation
gem "mini_magick" # Additional image processing support

# File Storage
gem "aws-sdk-s3" # Amazon S3 file storage

# HTML/XML Parsing
gem "nokogiri" # HTML and XML parsing

# HTTP Clients
gem "faraday" # HTTP client library
gem "faraday-http-cache" # HTTP caching for Faraday
gem "httparty" # RESTful API client

# Internationalization
gem "rails-i18n" # Rails I18n support
gem "i18n" # Internationalization gem
gem "i18n_data" # Data for country names and other I18n resources

# Performance Monitoring
gem "newrelic_rpm" # New Relic monitoring

# Active Storage Validations
gem "active_storage_validations" # Validation support for Active Storage

# Server
gem "puma", ">= 5.0" # Web server for production and development

# Background Jobs
gem "sidekiq" # Background job processing


gem "dotenv-rails", groups: [ :development, :test ]

gem 'stripe'

# Development Group
group :development do
  gem "bootsnap", require: false # Speed up boot time
  gem "web-console" # Rails console in the browser
  gem "letter_opener"
end

# Development and Test Group
group :development, :test do
  gem "brakeman", require: false # Static analysis for security vulnerabilities
  gem "rubocop-rails-omakase", require: false # Ruby style enforcement

  # Debugging
  gem "debug" # Ruby debugging

  # Testing Frameworks
  gem "capybara" # Integration testing
  gem "dotenv-rails"
end

# Test Group
group :test do
  gem "email_spec" # Email testing utilities
  gem "launchy" # Open files in the browser
  gem "selenium-webdriver" # WebDriver support for integration tests
end
