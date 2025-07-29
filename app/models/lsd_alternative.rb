# app/models/lsd_alternative.rb
class LsdAlternative < ApplicationRecord
  self.table_name = 'lsd_alternatives'

  alias_attribute :en_us,            :"en-US"
  alias_attribute :es_mx,            :"es-MX"
  alias_attribute :lsd_checklist_id, :lsd_checklists_id

  belongs_to :lsd_checklist, foreign_key: 'lsd_checklists_id'
  has_many   :lsd_decisionalternatives,
             class_name:  'LsdDecisionalternative',
             foreign_key: 'lsd_alternatives_id',
             dependent:   :destroy

   validates :en_us,
            presence: true,
            uniqueness: {
              scope: :lsd_checklists_id,
              message: "has already been added to that Decision Checklist"
            }
  validates :es_mx,
            presence: true,
            uniqueness: {
              scope: :lsd_checklists_id,
              message: "has already been added to that Decision Checklist"
            }          
  validates :status,            presence: true, numericality: { only_integer: true }
  validates :lsd_checklists_id, presence: true

  # teach Ransack how to build en_us_cont etc. in a DB-agnostic way
  ransacker :en_us do |parent|
    parent.table[:'en-US']
  end

  ransacker :es_mx do |parent|
    parent.table[:'es-MX']
  end

  def self.ransackable_attributes(auth_object = nil)
    %w[
      id en_us es_mx status lsd_checklists_id lsd_checklist_id
      created_at updated_at
    ]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[lsd_checklist lsd_decisionalternatives]
  end
end