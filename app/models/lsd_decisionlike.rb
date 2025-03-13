class LsdDecisionlike < ApplicationRecord
  # Associations
  belongs_to :lsd_decision, foreign_key: "lsd_decisions_id"
  belongs_to :lsd_user

  # Validations
  validates :dl_like, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }


  # Callback to update `dl_updatedate` on update
  before_update :set_updated_at, if: :will_save_change_to_dl_like?

  private

  def set_updated_at
    self.dl_updatedate = Time.current
  end
end
