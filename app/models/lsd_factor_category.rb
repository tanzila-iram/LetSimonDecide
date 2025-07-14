class LsdFactorCategory < ApplicationRecord
  self.table_name = "lsd_factorcategories"

    # Allow these columns in ActiveAdmin filters/search
  def self.ransackable_attributes(auth_object = nil)
    %w[
      id
      key
      en-US
      es-MX
      lsd_checklists_ids
      created_at
      updated_at
    ]
  end

  # Allow no extra associations (or list any you need)
  def self.ransackable_associations(auth_object = nil)
    []
  end
  
end

