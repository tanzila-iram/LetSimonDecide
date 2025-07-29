class LsdFactorlist < ApplicationRecord
  # Associations
  has_many :lsd_checklists_factorlists, dependent: :destroy
  has_many :lsd_decisionfactors, foreign_key: :lsd_decisionfactorlist_id, dependent: :destroy
  has_and_belongs_to_many :checklists,
                          class_name:              "LsdChecklist",
                          join_table:              "lsd_checklists_factorlists",
                          foreign_key:             "lsd_factorlist_id",
                          association_foreign_key: "lsd_checklists_id"
  # Validations
  validates :lsd_factorcategories_ids, presence: true
  validates :"en-US", presence: true
  validates :"es-MX", presence: true

  # Scopes
  scope :active, -> { where(status: 1) }
  scope :locale_name, ->(locale) { select(:id, :lsd_factorcategories_ids, locale.to_sym) }

  # Class Methods

  def self.checklist_map_for_category_ids(category_ids)
    decision_map = Hash.new { |h, k| h[k] = [] }

    where("lsd_factorcategories_ids REGEXP ?", "(^|,)(#{category_ids.join('|')})(,|$)")
      .includes(:checklists)
      .find_each do |fl|

      category_ids_for_factor = fl.lsd_factorcategories_ids
                                   .to_s
                                   .split(",")
                                   .map(&:strip)
                                   .reject(&:blank?)
                                   .map(&:to_i)
                                   .reject(&:zero?)

      relevant_cat_ids = category_ids_for_factor & category_ids

      relevant_cat_ids.each do |cat_id|
        decision_map[cat_id].concat(fl.checklist_ids)
      end
    end

    decision_map.transform_values(&:uniq)
  end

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

  def self.factor_help_list(categorynames_hash, factors_id_hash, factors_name_hash, checklist_categories, help_factors, language)
    categories = get_factor_categories_names(checklist_categories, language)

    categories.each do |category|
      categorynames_hash[category.id.to_s] = category[language.to_sym]
      factors_id_hash[category.id.to_s] = ""
      factors_name_hash[category.id.to_s] = ""
    end

    # help_factors is the checklist factors
    help_factors.each do |factor|
      factor_categories_ids = factor.lsd_factorcategories_ids.to_s.strip.split(" ")

      factor_categories_ids.each do |category_id|
        if factors_id_hash[category_id]
          factors_id_hash[category_id] += ";#{factor.id}"
          factors_name_hash[category_id] += "_&&_#{factor[language.to_sym]}"
        end
      end
    end
  end

  def self.get_factor_categories_names(categories, language)
    column_name = Arel.sql("`#{language}`") # ✅ Safe reference
    LsdFactorCategory.where(id: categories).select(:id, column_name) # ✅ Returns objects instead of arrays
  end

  def self.get_top10factorsbydecision(checklist, locale)
    LsdFactorlist
      .select("lsd_factorlists.id, MAX(lsd_decisionfactors.df_name) AS df_name")  # ✅ Include df_name
      .joins("INNER JOIN lsd_decisionfactors
                 ON lsd_factorlists.id = lsd_decisionfactors.lsd_decisionfactorlist_id")
      .joins("INNER JOIN lsd_decisions
                 ON lsd_decisionfactors.lsd_decisions_id = lsd_decisions.id")
      .where("lsd_factorlists.status = ?
              AND lsd_decisions.lsd_checklist_id = ?
              AND lsd_decisions.d_language = ?",
             '1', checklist.to_i, locale)
      .group("lsd_factorlists.id")  # ✅ Correct grouping
      .order("COUNT(lsd_decisionfactors.id) DESC")  # ✅ Order by occurrence
      .limit(5)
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

  # Tell Ransack which columns may be used in filters/searches
  def self.ransackable_attributes(auth_object = nil)
    %w[
      id
      en-US
      es-MX
      status
      lsd_factorcategories_ids
      created_at
      updated_at
    ]
  end

  # Tell Ransack which associations can be traversed in filters
  def self.ransackable_associations(auth_object = nil)
    %w[
      checklists
      lsd_checklists_factorlists
      lsd_decisionfactors
    ]
  end

   # Virtual attribute for check‐boxes:
  def factorcategory_ids
    lsd_factorcategories_ids.to_s.split(',').map(&:to_i)
  end
  def factorcategory_ids=(ids)
    self.lsd_factorcategories_ids = ids.reject(&:blank?).map(&:to_i).uniq.join(',')
  end

  # Virtual attribute for new‐category names:
  attr_accessor :new_category_keys

   after_save :sync_factorcategories_to_checklists!

   # normalize inputs
  def factorcategory_ids=(ids)
    self.lsd_factorcategories_ids = Array(ids).reject(&:blank?).map(&:to_i).uniq.sort.join(",")
  end

  def checklist_ids=(ids)
    super Array(ids).reject(&:blank?).map(&:to_i).uniq
  end

  validate :unique_name_per_decision_checklist

  private

  def sync_factorcategories_to_checklists!
    # build the integer array of categories you just checked
    new_cats = factorcategory_ids

    # for each checklist you attached to this factorlist…
    checklists.find_each do |chk|
      # parse its existing CSV of factorcategories
      old = chk.factorcategories.to_s
               .split(',')
               .map(&:strip)
               .map(&:to_i)

      # union in your new ones
      merged = (old | new_cats).reject(&:zero?)

      # write it back as a CSV string
      chk.update_column(:factorcategories, merged.join(','))
    end
  end

  def unique_name_per_decision_checklist
    return if self["en-US"].blank? || checklist_ids.blank?

    # find any other FactorList with the same name
    scope = LsdFactorlist.where("`en-US` = ?", self["en-US"])
    scope = scope.where.not(id: id) if persisted?

    # now check if it shares *any* checklist
    duplicate_exists = scope.joins(:checklists)
                             .where(lsd_checklists_factorlists: { lsd_checklists_id: checklist_ids })
                             .distinct
                             .exists?

    if duplicate_exists
      errors.add(
        :"en-US",
        "has already been used in one of the selected Decision Types"
      )
    end
  end
  
end
