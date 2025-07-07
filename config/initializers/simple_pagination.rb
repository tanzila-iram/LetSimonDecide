if defined?(WillPaginate)
  require 'will_paginate/array'
  ActiveAdmin.setup do |config|
    config.default_per_page = 25 # or any value you want
    # config.pagination_total = false  # REMOVE or COMMENT THIS OUT
  end

  # Add compatibility for 'per' and 'total_count' methods
  module WillPaginate
    module ActiveRecord
      module RelationMethods
        def per(value = nil)
          per_page(value)
        end
        def total_count
          count
        end
      end
    end
  end
end
