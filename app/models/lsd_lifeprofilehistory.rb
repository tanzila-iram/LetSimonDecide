class LsdLifeprofilehistory < ApplicationRecord
  # Admin table 'lsd_lifeprofilehistories'.
  # The table contains the goals, current situations, activities, and decision style at decision creation moment.

  # Associations
  # belongs_to :lsd_decision
  belongs_to :lsd_decision, class_name: 'LsdDecision', foreign_key: 'lsd_decisions_id'

  # Serialize arrays for text storage with JSON coder
  # serialize :goals, Array
  # serialize :currentsituations, Array
  # serialize :activities, Array
  # serialize :personalitytype, Hash

  validates :goals, :currentsituations, :activities, presence: true
  validates :total_goals, :total_currentsituations, :total_activities,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  # Class Methods

  # Create a new history record
  def self.create_history(userid, decisionid)
    goals = LsdGoal.list_all(userid)
    current_situations = LsdCurrentsituation.list_all(userid)
    activities = LsdFavoriteactivity.list_all(userid)
    personality_type = LsdPersonalitytype.get_personality_type(userid)

    history = LsdLifeprofilehistory.new(
      lsd_decisions_id: decisionid,
      goals: goals.presence || [],
      currentsituations: current_situations.presence || [],
      activities: activities.presence || [],
      personalitytype: personality_type || [],

      # Calculating totals
      total_goals: goals&.size || 0,
      total_currentsituations: current_situations&.size || 0,
      total_activities: activities&.size || 0
    )
    # Save the history record and handle errors
    if history.save
      history
    else
      raise ActiveRecord::RecordInvalid, history
    end
  end

  # Update the history record
  def self.updateHistory(userid, decisionid, params = {})
    goals = LsdGoal.list_all(userid)
    currentsituation = LsdCurrentsituation.list_all(userid)
    activities = LsdFavoriteactivity.list_all(userid)
    personalitytype = LsdPersonalitytype.get_personality_type(userid)

    # Ensure we find the history
    history = find_by(lsd_decisions_id: decisionid)
    return unless history

    # Validate and sanitize parameters
    history_params = {
      goals: Array.wrap(goals.presence || []),
      currentsituations: Array.wrap(currentsituation.presence || []),
      activities: Array.wrap(activities.presence || []),
      personalitytype: personalitytype,
      total_goals: goals.size,
      total_currentsituations: currentsituation.size,
      total_activities: activities.size
    }

    # Optionally, include additional fields from params[:history]
    if params[:history].is_a?(Hash)
      history_params.merge!(params[:history])
    end

    # Update the history record
    history.update(history_params)
  end

  # Get decision history
  def self.getdecisionHistory(decisionid)
    find_by(lsd_decisions_id: decisionid)
  end
end
