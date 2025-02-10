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
    valid_locales = ["en-US", "fr-FR", "de-DE"] # Define allowed locales
    column_arel = Arel.sql("`#{locale}`")

    joins(:lsd_checklists_factorlists)
      .where(lsd_checklists_factorlists: { lsd_checklists_id: checklist })
      .where.not(locale => '')
      .where(status: '1')
      .select(:id, :lsd_factorcategories_ids, column_arel)
      .order(column_arel)
  end
  

  def self.returnFactorList_ws(locale, checklist)
    # column_arel = Arel.sql("`#{locale}`")

    # joins(:lsd_checklists_factorlists)
    #   .where(lsd_checklists_factorlists: { lsd_checklists_id: checklist })
    #   .where.not(locale => '')
    #   .where(status: '1')
    #   .order(column_arel)
    #   .pluck(:id, :lsd_factorcategories_ids, column_arel)
    left_joins(:checklists)
      .where(lsd_checklists_factorlists: { lsd_checklists_id: checklist })
      .where("#{locale} != '' AND status = 1")
      .locale_name(locale)
      .select("#{locale} AS name")
      .order(locale => :asc)
  end

  def self.factor_help_list(categorynames_hash, factors_id_hash, factors_name_hash, checklistcategories, help_factors, language)
    categories = get_factor_categories_names(checklistcategories, language)
    categories.each do |category|
      categorynames_hash[category[:id].to_s] = category[language]
      factors_id_hash[category[:id].to_s] = ""
      factors_name_hash[category[:id].to_s] = ""
    end

    column = ActiveRecord::Base.connection.quote_column_name(language)  # Properly escape column
    help_factors.each do |factor|
      factor.lsd_factorcategories_ids.strip.split(" ").each do |category|
        if factors_id_hash[category.to_s].present?
          factors_id_hash[category.to_s] += ";#{factor.id}"
          factors_name_hash[category.to_s] += "_&&_#{factor[language]}"  # Use language as a string
        end
      end
    end
  end
  
  def self.get_factor_categories_names(categories, language)
    where(id: categories)
      .pluck(:id,  Arel.sql("`#{language}`"))  # Alias column as 'localized_name'
      .map { |id, name| { id: id, language => name } }
  end
  

  def self.get_top10factorsbydecision(checklist, locale)
    joins(:lsd_decisionfactors)
      .joins("INNER JOIN lsd_decisions ON lsd_decisionfactors.lsd_decisions_id = lsd_decisions.id")
      .where(status: '1')
      .where(lsd_decisions: { lsd_checklist_id: checklist, d_language: locale })
      .group("lsd_factorlists.id")
      .select("COUNT(lsd_factorlists.id) AS total, lsd_factorlists.id, ANY_VALUE(lsd_decisionfactors.df_name) AS df_name")
      .order(Arel.sql("total DESC"))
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
