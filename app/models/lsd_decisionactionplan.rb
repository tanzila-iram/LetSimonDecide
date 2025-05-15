class LsdDecisionactionplan < ApplicationRecord
  # Associations
  belongs_to :lsd_decision, class_name: 'LsdDecision', foreign_key: 'lsd_decisions_id'

  # Validations
  validates :lsd_decisions_id, presence: true
  validates :ap_what, :ap_who, :ap_when, :ap_status, presence: true

  # Deserialize method for restoring serialized data
  def self.deserialize(db_string)
    return {} if db_string.nil? || db_string.empty?
    
    # Try YAML first (seems to be your actual format)
    begin
      require 'yaml'
      return YAML.safe_load(db_string)
    rescue => e
      Rails.logger.error("YAML deserialization failed: #{e.message}")
    end
    
    # Try Marshal next (in case some are in this format)
    begin
      return Marshal.restore(db_string)
    rescue => e
      Rails.logger.error("Marshal deserialization failed: #{e.message}")
    end
    
    # Try JSON last (for future compatibility)
    begin
      return JSON.parse(db_string)
    rescue => e
      Rails.logger.error("JSON deserialization failed: #{e.message}")
    end
    
    # If all methods fail, return empty hash
    {}
  end
  
  # For saving new data in JSON format
  def self.serialize(data)
    JSON.generate(data)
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
      next unless params[:"what#{i}"]&.strip&.present? &&
                  params[:"who#{i}"]&.strip&.present? &&
                  params[:"when#{i}"]&.strip&.present?
  
      key = "w_#{i - 1}"  # Correctly format key as a string
  
      what_arr[key] = params[:"what#{i}"]
      who_arr[key] = params[:"who#{i}"]
      when_arr[key] = params[:"when#{i}"]
      status_arr[key] = params[:"status#{i}"]
    end
  end
  
end
