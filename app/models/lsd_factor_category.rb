class LsdFactorCategory < ApplicationRecord
  has_and_belongs_to_many :checklists,
                          class_name:              "LsdChecklist",
                          join_table:              "lsd_checklists_factorlists",
                          foreign_key:             "lsd_factorlist_id",
                          association_foreign_key: "lsd_checklists_id"
  before_validation :generate_key_from_english, on: [:create, :update]
  
  def parsed_lsd_checklists_ids
    lsd_checklists_ids
      .to_s
      .split(",")
      .map(&:strip)
      .reject(&:blank?)
      .map(&:to_i)
      .reject(&:zero?)
  end
  
  # Allow the form to post as an Array
  def lsd_checklists_ids=(vals)
    csv = Array(vals)
            .reject(&:blank?)
            .map(&:to_i)
            .sort
            .join(",")
    super(csv)
  end

  # Normalize before validating (in case someone assigns the CSV directly)
  before_validation do
    if attribute_before_type_cast("lsd_checklists_ids").is_a?(Array)
      self.lsd_checklists_ids = attribute_before_type_cast("lsd_checklists_ids")
    end
  end

  validates :lsd_checklists_ids, presence: true
  validates :"en-US", presence: true
  validates :"es-MX", presence: true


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

  private

  def generate_key_from_english
    # only if nobody set `key` manually and we do have an English name
    if key.blank? && (en = self[:'en-US']).present?
      # parameterize → downcase, strip, replace non-alphanum with underscores
      self.key = en.to_s.parameterize(separator: '_')
    end
  end
  
end

