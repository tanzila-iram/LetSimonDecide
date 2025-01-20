class LsdFactorlist < ApplicationRecord
  # Associations
  has_many :lsd_checklists_factorlists, dependent: :destroy
  has_many :lsd_decisionfactors, foreign_key: :lsd_decisionfactorlist_id, dependent: :destroy
  has_and_belongs_to_many :checklists, class_name: "LsdChecklist", join_table: "lsd_checklists_factorlists"

  # Validations
  validates :lsd_factorcategories_ids, presence: true
  validates :"en-US", presence: true
  validates :"es-MX", presence: true
  validates :status, presence: true

  # Scopes
  scope :active, -> { where(status: 1) }
  scope :locale_name, ->(locale) { select(:id, :lsd_factorcategories_ids, locale.to_sym) }

  # Class Methods

  def self.returnFactorList(locale, checklist)
    left_joins(:checklists)
      .where(lsd_checklists_factorlists: { lsd_checklists_id: checklist })
      .where("#{locale} != '' AND status = 1")
      .locale_name(locale)
      .order(locale => :asc)
  end

  def self.returnFactorList_ws(locale, checklist)
    left_joins(:checklists)
      .where(lsd_checklists_factorlists: { lsd_checklists_id: checklist })
      .where("#{locale} != '' AND status = 1")
      .locale_name(locale)
      .select("#{locale} AS name")
      .order(locale => :asc)
  end

  def self.factorHelpList(categorynames_hash, factors_id_hash, factors_name_hash, checklistcategories, help_factors, language)
    categories = get_factor_categories_names(checklistcategories, language)
    categories.each do |category|
      categorynames_hash[category[:id].to_s] = category[language]
      factors_id_hash[category[:id].to_s] = ""
      factors_name_hash[category[:id].to_s] = ""
    end

    help_factors.each do |factor|
      factor.lsd_factorcategories_ids.strip.split(" ").each do |category|
        if factors_id_hash[category.to_s].present?
          factors_id_hash[category.to_s] += ";#{factor.id}"
          factors_name_hash[category.to_s] += "_&&_#{factor[language.to_sym]}"
        end
      end
    end
  end

  def self.get_factorcategoriesnames(categories, language)
    where(id: categories)
      .pluck(:id, language.to_sym)
      .map { |id, name| { id: id, language => name } }
  end

  def self.get_top10factorsbydecision(checklist, locale)
    joins(:decisions)
      .where(status: 1, lsd_decisions: { lsd_checklist_id: checklist, d_language: locale })
      .select("COUNT(lsd_factorlists.id) AS total, lsd_factorlists.id, lsd_decisionfactors.df_name")
      .group(:id)
      .order(total: :desc)
      .limit(10)
  end

  def self.get_factors_iphone_ws(checklist, locale)
    joins(:decisions)
      .where(status: 1, lsd_decisions: { lsd_checklist_id: checklist, d_language: locale })
      .select("COUNT(lsd_factorlists.id) AS total, lsd_factorlists.id, lsd_decisionfactors.df_name")
      .group(:id)
      .order(df_name: :asc)
  end

  def self.get_total_factors_used
    joins(:lsd_decisionfactors)
      .distinct
      .count(:df_name)
  end
end
