

# Slim base image with Ruby 3.3.5 for Rails 8 will reduce final image size
ARG RUBY_VERSION=3.3.5

FROM docker.io/library/ruby:$RUBY_VERSION-slim AS base

# Install system dependencies
RUN apt-get update -qq && apt-get install -y \
  build-essential \
  libpq-dev \
  libmariadb-dev-compat \
  libmariadb-dev \
  default-mysql-client \
  nodejs \
  yarn \
  nano

# Set environment variables
ARG RAILS_ENV=production
ENV RAILS_ENV=${RAILS_ENV}

# Create and set the working directory
WORKDIR /app

# Copy application code
COPY . /app

# Install Bundler and dependencies
RUN gem install bundler -v '~> 2.4' && bundle install --jobs 4

# RUN RAILS_ENV=${RAILS_ENV} \
#     ./bin/rails assets:precompile;

RUN RAILS_ENV=${RAILS_ENV} \
    DOMAIN_NAME="stub" \
    DB_USERNAME="stub" \
    DB_PASSWORD="stub" \
    DB_NAME="stub" \
    DB_HOST="stub" \
    DB_PORT="stub" \
    SECRET_KEY_BASE="stub" \
    STRIPE_PUBLIC_KEY="stub" \
    STRIPE_SECRET_KEY="stub" \
    STRIPE_WEBHOOK_SECRET="stub" \
    CORE_MONTHLY_PRICE_ID="stub" \
    CORE_ANNUAL_COMMIT_MONTHLY_PRICE_ID="stub" \
    CORE_ANNUAL_PREPAID_PRICE_ID="stub" \
    PREMIUM_MONTHLY_PRICE_ID="stub" \
    PREMIUM_ANNUAL_COMMIT_MONTHLY_PRICE_ID="stub" \
    PREMIUM_ANNUAL_PREPAID_PRICE_ID="stub" \
    FULL_MONTHLY_PRICE_ID="stub" \
    FULL_ANNUAL_COMMIT_MONTHLY_PRICE_ID="stub" \
    FULL_ANNUAL_PREPAID_PRICE_ID="stub" \
    bundle exec rails assets:precompile;


# Expose the Rails server port
EXPOSE 3000

# Default command to run the Rails server
CMD ["rails", "server", "-b", "0.0.0.0"]
