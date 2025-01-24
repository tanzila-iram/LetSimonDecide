# Base image with Ruby 3.3.5 for Rails 8
FROM ruby:3.3.5

# Install system dependencies
RUN apt-get update -qq && apt-get install -y \
  build-essential \
  libpq-dev \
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

# Precompile assets (only in development)
RUN if [ "$RAILS_ENV" = "development" ]; then \
      echo "Precompiling assets for development"; \
      SECRET_KEY_BASE=dummy_key bundle exec rails assets:precompile; \
    else \
      echo "Skipping asset precompilation for production"; \
    fi

# Expose the Rails server port
EXPOSE 3000

# Default command to run the Rails server
CMD ["rails", "server", "-b", "0.0.0.0"]
