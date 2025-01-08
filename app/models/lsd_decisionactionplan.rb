class LsdDecisionactionplan < ApplicationRecord
  # Associations
  belongs_to :lsd_decision

  # Validations
  validates :lsd_decisions_id, presence: true
  validates :ap_what, :ap_who, :ap_when, :ap_status, presence: true

  # Deserialize method for restoring serialized data
  def self.deserialize(db_string)
    Marshal.restore(db_string) # Ruby 3.x method
  end

  # Method to handle parameters and populate action plan arrays
  def self.doHash(params, what_arr, when_arr, who_arr, status_arr, action)
    if action == 1 # Edit
      what_arr["w_0"] = params[:what1]
      when_arr["w_0"] = params[:when1]
      who_arr["w_0"] = params[:who1]
      status_arr["w_0"] = params[:status1]
    else # Create
      what_arr["w_0"] = params.dig(:lsd_decisionactionplan, :ap_what)
      when_arr["w_0"] = params.dig(:lsd_decisionactionplan, :ap_when)
      who_arr["w_0"] = params.dig(:lsd_decisionactionplan, :ap_who)
      status_arr["w_0"] = params.dig(:lsd_decisionactionplan, :ap_status)
    end

    (2..10).each do |i|
      if params[:"what#{i}"]&.strip&.present? && params[:"who#{i}"]&.strip&.present? && params[:"when#{i}"]&.strip&.present?
        what_arr["w_#{i - 1}"] = params[:"what#{i}"]
        who_arr["w_#{i - 1}"] = params[:"who#{i}"]
        when_arr["w_#{i - 1}"] = params[:"when#{i}"]
        status_arr["w_#{i - 1}"] = params[:"status#{i}"]
      end
    end
  end
end
