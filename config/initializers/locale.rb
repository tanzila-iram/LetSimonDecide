# config/initializers/locale.rb

# Set up the available locales
I18n.available_locales = [:en, :'en-US', :es, :'es-MX']

# Set the default locale
I18n.default_locale = :'en-US'

# Ensure all locale strings and symbols are properly recognized
module I18n
  class << self
    alias_method :original_locale=, :locale=
    
    def locale=(new_locale)
      new_locale = new_locale.to_s.to_sym if new_locale.is_a?(String)
      self.original_locale = new_locale
    end
    
    alias_method :original_locale, :locale
    
    def locale
      original_locale
    end
    
    # Ensure consistent comparison by converting to strings
    def normalize_locale(locale)
      locale.to_s
    end
  end
end