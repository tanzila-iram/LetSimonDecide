# app/models/lsd_checklist.rb
require 'ostruct'

class LsdChecklist < ApplicationRecord
  belongs_to :alternative, class_name: "LsdAlternative", foreign_key: :alternatives, optional: true
  belongs_to :factor, class_name: "LsdFactorlist", foreign_key: :factors, optional: true
  belongs_to :resource, class_name: "LsdResource", foreign_key: :resources, optional: true
  has_many :lsd_resources,foreign_key: 'lsd_checklists_id',dependent:   :destroy
  has_many :lsd_scorefactortips,foreign_key: 'lsd_checklist_id',dependent:   :destroy
  has_many :lsd_checklists_factorlists,
           foreign_key: 'lsd_checklists_id',
           dependent:   :destroy
  has_many :factorlists,
           through:   :lsd_checklists_factorlists,
           source:    :lsd_factorlist


  has_many :lsd_alternatives, foreign_key: "lsd_checklists_id",dependent:   :destroy
   has_one :translation,
    class_name: 'LsdChecklistTranslation',
    primary_key: :key,
    foreign_key: :key,
    inverse_of: :lsd_checklist

  accepts_nested_attributes_for :translation, update_only: true
  after_create :seed_translation
  # Validations
  validates :key, presence: true, uniqueness: true
  validates :category_key, presence: true
  validates :state, presence: true, numericality: { only_integer: true }
  before_validation :set_defaults, on: :create

  # Scopes
  scope :active, -> { where(state: 1) }

  STATE_OPTIONS = [
    [ "Active",   1 ],
    [ "Inactive", 0 ]
  ].freeze
  # Class Methods
  # SIMPLE FIX: Generate human-readable text from key
  def self.list_all(locale)
    includes(:translation)
      .where(state: 1)
      .order(:category_key, :key)
      .map do |chk|
        # pull from translations table if present and non-blank
        trans = chk.translation
        text  = trans&.public_send(locale)&.presence || chk.locale
        desc  = trans&.public_send("desc_#{locale}") || ""

        OpenStruct.new(
          id:           chk.id,
          category_key: chk.category_key,
          grydz_script: chk.grydz_script,
          locale:       text,
          description:  desc
        )
      end
  end

  def self.localized_labels(locale)
    includes(:translation)
      .where(state: 1)
      .order(:category_key, :key)
      .each_with_object({}) do |chk, h|
        text = chk.translation&.public_send(locale)&.presence || chk.key.titleize
        h[chk.id] = text
      end
  end

  def self.category_options(locale = I18n.locale.to_s)
    list_all(locale)
      .map(&:category_key)
      .uniq
      .map do |cat_key|
        human = cat_key
                  .sub(/^opt_/, '')
                  .tr('_', ' ')
                  .titleize
        ["#{human} Decisions", cat_key]
      end
  end

  # Check if a checklist has alternatives
  def self.has_alternative(checklist_id)
    LsdAlternative.exists?(lsd_checklists_id: checklist_id, status: 1) ? 1 : 0
  end
  

  # Check if a checklist has resources
  def self.has_resources(checklist_id)
    res = find_by_sql(["SELECT resources FROM lsd_checklists WHERE id = #{checklist_id} LIMIT 1"])
    res ? res : nil
  end

  # Retrieve factor categories for a checklist
  def self.factorcategories(checklist_id)
    find_by(id: checklist_id)&.factorcategories
  end

  # Retrieve wiki content
  def self.wiki(checklist_id, locale)
    column_name = "`CLT`.`wiki_#{locale}`"  # Escape column name properly

    joins("INNER JOIN lsd_checklisttranslations CLT ON CLT.id = lsd_checklists.id")
      .where("lsd_checklists.id = ?", checklist_id)
      .pluck(Arel.sql(column_name))  # Use Arel.sql to explicitly allow safe SQL execution
      .first
  end

  # Retrieve Google content
  def self.google(checklist_id, locale)
    column_name = "`CLT`.`google_#{locale}`"  # Ensure column name is properly escaped

    joins("INNER JOIN lsd_checklisttranslations CLT ON CLT.id = lsd_checklists.id")
      .where("lsd_checklists.id = ?", checklist_id)
      .pluck(Arel.sql(column_name))  # Use Arel.sql to explicitly allow safe SQL execution
      .first
  end

  # Retrieve new checklists for the homepage
  def self.newChecklists(locale)
    where(flag: 1)
      .select("id, `key`")
      .order("`key`")
      .map do |record|
        human_readable = record.key.to_s
          .gsub(/^opt_/, '')
          .gsub(/_/, ' ')
          .split(' ')
          .map(&:capitalize)
          .join(' ')
          .gsub(/\bI\b/, 'I')
        
        OpenStruct.new(
          id: record.id,
          name: human_readable
        )
      end
  end

  def self.ransackable_attributes(auth_object = nil)
    [
      "id",
      "key",
      "flag",
      "category_key",
      "alternatives",
      "factors",
      "resources",
      "grydz_script",
      "state",
      "factorcategories",
      "created_at",
      "updated_at"
    ]
  end

  def self.ransackable_associations(auth_object = nil)
    ["lsd_alternatives", "alternative", "factor", "resource", "lsd_resources", "lsd_scorefactortips"]
  end

  def locale
  key
    .sub(/^opt_/, '')
    .tr('_',' ')
    .split
    .map(&:capitalize)
    .join(' ')
  end

  def self.grouped_for_select(locale = I18n.locale)
    list_all(locale.to_s)
      .group_by(&:category_key)
      .map do |category_key, checks|
        human_label = category_key.to_s
                                   .sub(/^opt/, "")
                                   .tr("_", " ")
                                   .split.map(&:capitalize).join(" ") + " Decisions"
        [human_label, checks.map { |chk| [chk.locale, chk.id] }]
      end
  end


  private

  def set_defaults
    self.flag ||= 0
    self.alternatives ||= 0
    self.factors ||= 0
    self.resources ||= 0
    self.grydz_script ||= ''
    self.state ||= 1
    self.factorcategories ||= ''
  end

  def default_translation_attributes
    {
      "en-US" => key.to_s.humanize,
      "es-MX" => "",
      "desc_en-US" => "",
      "desc_es-MX" => "",
      "wiki_en-US" => "",
      "wiki_es-MX" => "",
      "google_en-US" => "",
      "google_es-MX" => ""
    }
  end

  def seed_translation
    # Create translation record after checklist is created
    return if LsdChecklistTranslation.exists?(key: self.key)
    
    LsdChecklistTranslation.create!(
      key: self.key,
      "en-US" => self.key.humanize,
      "es-MX" => "",
    )
  end
end