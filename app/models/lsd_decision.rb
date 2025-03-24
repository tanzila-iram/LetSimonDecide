class LsdDecision < ApplicationRecord
  belongs_to :lsd_user, class_name: "LsdUser", foreign_key: "lsd_users_id"
  belongs_to :lsd_checklist

  has_many :lsd_decisionalternatives, class_name: "LsdDecisionalternative", foreign_key: "lsd_decisions_id", dependent: :destroy
  has_many :lsd_decisioncomments, foreign_key: "lsd_decisions_id", dependent: :destroy
  has_many :lsd_decisionfactors, class_name: "LsdDecisionfactor", foreign_key: "lsd_decisions_id", dependent: :destroy
  has_many :lsd_decisionlikes, foreign_key: "lsd_decisions_id", dependent: :destroy
  has_many :lsd_decisionlifematches, class_name: "LsdDecisionlifematch", foreign_key: "lsd_decisions_id", dependent: :destroy
  has_many :lsd_decisionscorefactors, class_name: "LsdDecisionscorefactor", foreign_key: "lsd_decisions_id", dependent: :destroy
  has_many :lsd_decisionpointofviews, class_name: "LsdDecisionpointofview", foreign_key: "lsd_decisions_id", dependent: :destroy
  has_many :lsd_decisionmatchsituations, class_name: "LsdDecisionmatchsituation", foreign_key: "lsd_decisions_id", dependent: :destroy
  has_many :lsd_decisionmatchactivities, class_name: "LsdDecisionmatchactivity", foreign_key: "lsd_decisions_id", dependent: :destroy
  has_many :lsd_decisionmatchpersonalities, foreign_key: "lsd_decisions_id", dependent: :destroy
  has_many :lsd_decisionmatchgoals, class_name: "LsdDecisionmatchgoal", foreign_key: "lsd_decisions_id", dependent: :destroy
  # has_one :lsd_personalitytype, class_name: 'LsdPersonalitytype', foreign_key: 'lsd_users_id'
  # has_one :lsd_lifeprofilehistory, class_name: 'LsdLifeprofilehistory', foreign_key: 'lsd_decisions_id'

  has_one :lsd_lifeprofilehistory, foreign_key: "lsd_decisions_id", dependent: :destroy
  # enum d_language: { "en-US": "en-US", "es-MX": "es-MX" }, _suffix: true
  # enum d_importance: {
  #   opt_importance_somewhat_important: "opt_importance_somewhat_important",
  #   opt_importance_important: "opt_importance_important",
  #   opt_importance_very_important: "opt_importance_very_important"
  # }, _suffix: true

  # enum d_seccioncomeback: {
  #   lsd_decisions: "lsd_decisions",
  #   lsd_decisions_new_tools: "lsd_decisions/new/tools",
  #   lsd_decisionalternatives: "lsd_decisionalternatives",
  #   lsd_decisionfactors: "lsd_decisionfactors",
  #   lsd_decisionfactors_new_importance: "lsd_decisionfactors/new/importance",
  #   lsd_decisionscorefactors: "lsd_decisionscorefactors",
  #   lsd_decisions_show_decisionprocess: "lsd_decisions/show/decisionprocess",
  #   lsd_decisionmatchgoals: "lsd_decisionmatchgoals",
  #   lsd_decisionmatchsituations: "lsd_decisionmatchsituations",
  #   lsd_decisionmatchpersonalities: "lsd_decisionmatchpersonalities",
  #   lsd_decisionmatchactivities: "lsd_decisionmatchactivities",
  #   lsd_decisionpointofviews: "lsd_decisionpointofviews",
  #   lsd_decisions_show_decisionprocesscomplete: "lsd_decisions/show/decisionprocesscomplete",
  #   lsd_decisions_show_decisionsummary: "lsd_decisions/show/decisionsummary"
  # }, _suffix: true

  validates :d_name, presence: true
  validates :d_importance, presence: true
  # After save callback to return the last decision ID
  after_save :returnLastDecisionId

  # Return the decision ID for storing in session
  def returnLastDecisionId
    id
  end

  # Call stored procedure to copy a decision from "my tools"
  def self.duplicatedecision(id, tools = nil, exist_factors = nil)
    transaction do
      original = find(id)
      raise ActiveRecord::RecordNotFound, "Record with ID #{id} not found" unless original

      duplicate = original.dup
      if tools.present?
        # Remove any extra single quotes and format as comma-separated if multiple tools are provided
        sanitized_tools = tools.gsub(/'|"/, "")
        duplicate.d_selectedtools = sanitized_tools
      end

      # Uncomment and adapt if `exist_factors` is required
      # duplicate.exist_factors = exist_factors if exist_factors.present?

      if duplicate.save
        duplicate
      else
        raise ActiveRecord::RecordInvalid, "Failed to duplicate record: #{duplicate.errors.full_messages.join(', ')}"
      end
    end
  rescue ActiveRecord::RecordNotFound, ActiveRecord::RecordInvalid => e
    Rails.logger.error(e.message)
    nil
  end

  # Call stored procedure to copy a decision completely
  def self.duplicatedecision_complete(id, exist_factors)
    transaction do
      ActiveRecord::Base.connection.execute(
        ActiveRecord::Base.sanitize_sql_array([ "CALL duplicatedecision_complete(?, ?)", id, exist_factors ])
      )
      order(id: :desc).limit(1).pluck(:id).first
    end
  end

  # Call stored procedure to copy a decision profile with alternatives
  def self.duplicatedecision_profile_plus_alternatives(id, importance, name, objective, exist_factors)
    transaction do
      ActiveRecord::Base.connection.execute(
        ActiveRecord::Base.sanitize_sql_array([ "CALL duplicatedecision_profile_plus_alternatives(?, ?, ?, ?, ?)", id, name, importance, objective, exist_factors ])
      )
      order(id: :desc).limit(1).pluck(:id).first
    end
  end

  # Call stored procedure to copy a decision profile only
  def self.duplicatedecision_profile_only(id, checklist, importance, name, objective)
    transaction do
      ActiveRecord::Base.connection.execute(
        ActiveRecord::Base.sanitize_sql_array([ "CALL duplicatedecision_profile_only(?, ?, ?, ?, ?)", id, name, checklist, importance, objective ])
      )
      order(id: :desc).limit(1).pluck(:id).first
    end
  end

  # Update the selected tools field
  def self.updateTools(tools, decision)
    tools = tools.gsub(/^'|'$/, "")
    temp = tools == "chk_selectedtools_all" ? "chk_selectedtools_myscores,chk_selectedtools_mylifematch,chk_selectedtools_mypointsofview" : tools
    where(id: decision).update_all(d_selectedtools: tools, d_selectedtools_text: temp)
  end

  # Close decision (update blocked field to 1)
  def self.closeDecision(user_id)
    where(lsd_users_id: user_id)
      .where("d_selectedtools_text LIKE ?", "%chk_selectedtools_mylifematch%")
      .update_all(d_blocked: 1)
  end

  # Open decision (update blocked field to 0)
  def self.openDecision(decision_id)
    where(id: decision_id).update_all(d_blocked: 0)
  end

  # List all user session decisions
  def self.user_decisions(user_id, order_by)
    direction = order_by == "name" ? :asc : :desc
    where(lsd_users_id: user_id).order("d_#{order_by} #{direction}")
  end

  # List all user session decisions with specific tools
  def self.user_decisions_ws(user_id)
    where(lsd_users_id: user_id, d_selectedtools: "chk_selectedtools_myscores")
      .order(d_completedate: :desc)
  end

  # Get decision tools data
  def self.decision_tools(decision_id)
    where(id: decision_id).pluck(:d_selectedtools_text).first
  end

  # Returns the hide tools for menus
  def self.hide_tools(decision_id, hidden_tools)
    # Retrieve selected tools
    selected_tools = LsdDecision.decision_tools(decision_id)&.split(",") || []

    # Initialize hidden tools
    hidden_tools["hide_scores"] = 0
    hidden_tools["hide_lifematch"] = 0
    hidden_tools["hide_pointofview"] = 0

    # Set hidden tool values based on selection
    hidden_tools["hide_scores"] = 1 unless selected_tools.include?("chk_selectedtools_myscores")
    hidden_tools["hide_lifematch"] = 1 unless selected_tools.include?("chk_selectedtools_mylifematch")
    hidden_tools["hide_pointofview"] = 1 unless selected_tools.include?("chk_selectedtools_mypointsofview")
  end

  # Return Simon's Bubble text
  def self.simonBubble(user_id, importance, recommended_tool)
    style = LsdDecisionstyle.getdecisionstyle(user_id).to_s

    recommended_tool["tool"] = "lifematch" if %w[opt_importance_very_important opt_importance_important].include?(importance)

    case importance
    when "opt_importance_very_important"
      recommended_tool["bubble"] = case style
      when "opt_decisionstyle_analytical" then "decisiontool_analytical_veryimportant"
      when "opt_decisionstyle_balanced" then "decisiontool_balanced_veryimportant"
      when "opt_decisionstyle_intuitive" then "decisiontool_intuitive_veryimportant"
      else "decisiontool_veryimportant"
      end
    when "opt_importance_important"
      recommended_tool["bubble"] = case style
      when "opt_decisionstyle_analytical" then "decisiontool_analytical_important"
      when "opt_decisionstyle_balanced" then "decisiontool_balanced_important"
      when "opt_decisionstyle_intuitive" then "decisiontool_intuitive_important"
      else "decisiontool_important"
      end
    when "opt_importance_somewhat_important"
      recommended_tool["tool"] = "pointsofview"
      recommended_tool["bubble"] = case style
      when "opt_decisionstyle_analytical" then "decisiontool_analytical_somewhatimportant"
      when "opt_decisionstyle_balanced" then "decisiontool_balanced_somewhatimportant"
      when "opt_decisionstyle_intuitive" then "decisiontool_intuitive_somewhatimportant"
      else "decisiontool_somewhatimportant"
      end
    end
  end

  # Verify if Life Match is enabled
  def self.verifyLifematch(decisionid, hidden_tools, userid)
    lifematch_tool = LsdLifeprofilehistory.getdecisionHistory(decisionid)
    ds = LsdDecisionstyle.getresume_record(userid)

    hidden_tools["hide_scores"] = 0
    hidden_tools["hide_lifematch"] = 0
    hidden_tools["hide_pointofview"] = 0

    # Ensure that all necessary fields are available before proceeding
    if lifematch_tool.goals.to_s.blank? || lifematch_tool.currentsituations.to_s.blank? ||
       lifematch_tool.activities.to_s.blank? || lifematch_tool.personalitytype.to_s.blank? || ds.nil?
      if LsdGoal.count_records(userid).positive? &&
         LsdCurrentsituation.count_records(userid).positive? &&
         LsdPersonalitytype.count_records(userid).positive? &&
         LsdFavoriteactivity.count_records(userid).positive? && !ds.nil?
        # If all conditions met, update history
        LsdLifeprofilehistory.updateHistory(userid, decisionid, foo: "1")
      else
        hidden_tools["hide_lifematch"] = 1
      end
    end
  end

  # Review all data for match life profile
  def self.verifyLifeMatch_data(decision)
    LsdDecisionmatchgoal.existrecord_fordecision(decision) &&
      LsdDecisionmatchsituation.existrecord_fordecision(decision) &&
      LsdDecisionmatchpersonality.existrecord_fordecision(decision) &&
      LsdDecisionmatchactivity.existrecord_fordecision(decision)
  end

  # Handle section comeback option
  def self.goto_url(seccioncomeback)
    seccioncomeback == "none" ? lsd_decisionalternatives_path + "/new" : seccioncomeback
  end

  # List all user session decisions
  def self.decisionresume(decisionid)
    LsdDecision.find_by(id: decisionid)
  end

  # Update started field --> always set to 1, called from alternatives
  def self.updateStarted(decision)
    LsdDecision.where(id: decision).update_all(d_started: 1)
  end

  # Update comeback section
  def self.update_comeback(section, decision_ids)
    # Ensure the section is a plain string without additional quotes
    sanitized_section = section.delete_prefix("'").delete_suffix("'")

    LsdDecision.where(id: decision_ids).update_all(d_seccioncomeback: sanitized_section)
  end

  # Update section created, knowing navigation left bar options
  def self.updateSectionCreated(section, decision)
    LsdDecision.where(id: decision).update_all(d_seccioncreated: section.join(";"))
  end

  # Update new selected tools array
  def self.updateDecisionNewTools(selectedtools, decision)
    LsdDecision.where(id: decision).update_all(d_newselectedtool: selectedtools.join(";"))
  end

  # Update decision to private state
  def self.updateDecisionToPrivate(decision)
    LsdDecision.where(id: decision).update_all(d_public: 0)
  end

  # Get a decision section created
  def self.decisionSectionCreated_and_newtools(decisionid)
    LsdDecision.where(id: decisionid).select(:d_seccioncreated, :d_newselectedtool).first
  end

  # Update the decision with selected alternative ID
  def self.updateSelectedAlternative(decision, alternative, tie)
    LsdDecision.where(id: decision).update_all(
      d_bestoption: alternative, d_bestoption_tie: tie, d_completedate: DateTime.current
    )
  end

  # Remove selected alternative when SIMON recommends removal
  def self.removeSelectedAlternative(decision, alternative)
    LsdDecision.where(id: decision, d_bestoption: alternative).update_all(
      d_bestoption: 0, d_bestoption_tie: "foo", d_completedate: :d_creationdate
    )
  end

  # Retrieve alternative totals and factors total
  def self.retrieveTotals(total, total_factors, actualfactors, factor_importance, total_s, total_m, total_p, name, decision, activetools)
    toolsweights = {}
    totalfactors = actualfactors.size

    LsdDecision.calculateWeights(decision, totalfactors, toolsweights, activetools)

    if activetools.include?("chk_selectedtools_myscores")
      score_factors = LsdDecisionscorefactor.list_all(decision)
      if score_factors.present?
        i = 55
        score_factors.each do |alternative|
          alternative_weight = (alternative.dsf_total.to_f / (totalfactors * (totalfactors + 1) / 2)) / 5 # ponderacion
          subtotal = (alternative_weight * toolsweights.fetch("scores", 0.0)) + (i * 0.00000000000001)

          total[alternative.lsd_decisionalternatives_id.to_s] += subtotal
          total_s[alternative.lsd_decisionalternatives_id.to_s] = subtotal
          i += 1
        end
        total_s["percentage"] = toolsweights["scores"]

        # For score factors details
        score_factors.each do |factorlist|
          factorlist.dsf_factorscores.split(";").each do |factorscore|
            factors_array = factorscore.split(":")
            if actualfactors.include?(factors_array[0].to_i)
              total_factors["#{factorlist.lsd_decisionalternatives_id}_#{factors_array[0]}"] = factor_importance[factors_array[0].to_s] * factors_array[1].to_i
            end
          end
        end
      end
    end
    @toolsweights ||= {}

    if activetools.include?("chk_selectedtools_mylifematch")
      lifeMatch = LsdDecisionlifematch.list_all(decision)
      unless lifeMatch.nil?
        lifeMatch.each do |alternative|
          subtotal_goals = (alternative.dlm_goals_total.to_f / @toolsweights["goals_ponderate"]) * @toolsweights["goals"]
          subtotal_situation = (alternative.dlm_situation_total.to_f / @toolsweights["situation_ponderate"]) * @toolsweights["situation"]
          subtotal_personality = (alternative.dlm_personality_total.to_f / @toolsweights["personality_ponderate"]) * @toolsweights["personality"]
          subtotal_activities = (alternative.dlm_activities_total.to_f / @toolsweights["activities_ponderate"]) * @toolsweights["activities"]

          total["#{alternative.lsd_decisionalternative_id}"] += subtotal_goals + subtotal_situation + subtotal_personality + subtotal_activities
          total_m["#{alternative.lsd_decisionalternative_id}"] = subtotal_goals + subtotal_situation + subtotal_personality + subtotal_activities

          # store sub-tool totals
          total_m["#{alternative.lsd_decisionalternative_id}_goal"] = alternative.dlm_goals_total.to_i
          total_m["#{alternative.lsd_decisionalternative_id}_situation"] = alternative.dlm_situation_total.to_i
          total_m["#{alternative.lsd_decisionalternative_id}_personality"] = alternative.dlm_personality_total.to_i
          total_m["#{alternative.lsd_decisionalternative_id}_activity"] = alternative.dlm_activities_total.to_i

          total_m["#{alternative.lsd_decisionalternative_id}_goal_txt"] = "#{subtotal_goals}  #{@toolsweights["goals"]}"
          total_m["#{alternative.lsd_decisionalternative_id}_situation_txt"] = "#{subtotal_situation}  #{@toolsweights["situation"]}"
          total_m["#{alternative.lsd_decisionalternative_id}_personality_txt"] = "#{subtotal_personality}  #{@toolsweights["personality"]}"
          total_m["#{alternative.lsd_decisionalternative_id}_activity_txt"] = "#{subtotal_activities}  #{@toolsweights["activities"]}"
        end
        total_m["percentage"] = @toolsweights["goals"] + @toolsweights["situation"] + @toolsweights["activities"] + @toolsweights["personality"]
        total_m["lifematch"] = @toolsweights["lifematch_txt"]
      end
    end

    if activetools.include?("chk_selectedtools_mypointsofview")
      pointofView = LsdDecisionpointofview.list_all(decision)
      unless pointofView.nil?
        pointofView.each do |alternative|
          subtotal = (alternative.dpv_total.to_f / 20) * (@toolsweights["mypoints"] || 0) # Default to 0 if nil
          total["#{alternative.lsd_decisionalternatives_id}"] += subtotal
          total_p["#{alternative.lsd_decisionalternatives_id}"] = subtotal

          # store point of view totals
          points = alternative.dpv_match.split(":")
          total_p["#{alternative.lsd_decisionalternatives_id}_facts"] = points.include?("facts") ? 5 : 0
          total_p["#{alternative.lsd_decisionalternatives_id}_feelings"] = points.include?("feelings") ? 5 : 0
          total_p["#{alternative.lsd_decisionalternatives_id}_pessimistic"] = points.include?("pessimistic") ? 5 : 0
          total_p["#{alternative.lsd_decisionalternatives_id}_optimistic"] = points.include?("optimistic") ? 5 : 0
        end
      end
      total_p["percentage"] = @toolsweights["mypoints"]
    end
  end

  # calculate score totals for summary
  def self.calculateSummaryScores(total_scores, star_scores, min_to_max, factorsScore, factorsSort, url_images)
    total_scores[0] += factorsScore["#{min_to_max[-1][0]}"]
    total_scores[1] += factorsScore["#{min_to_max[-2][0]}"]
    total_scores[2] += min_to_max.size - 3 >= 0 ? factorsScore["#{min_to_max[-3][0]}"] : 0
    max = total_scores[0]
    star_scores[1] = star_scores[2] = ""
    star_scores[0] = "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />"

    if total_scores[1] >= max
      max = total_scores[1]
      star_scores[0] = total_scores[1] == total_scores[0] ? "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />" : ""
      star_scores[1] = "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />"
    end

    if total_scores[2] >= max
      max = total_scores[2]
      star_scores[0] = total_scores[2] == total_scores[0] ? "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />" : ""
      star_scores[1] = total_scores[2] == total_scores[1] ? "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />" : ""
      star_scores[2] = "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />"
    end
  end

  # calculate life match totals for summary
  def self.calculateSummaryLifeMatch(total_life, star_life, min_to_max, lifematch, url_images)
    total_life[0] += lifematch["#{min_to_max[-1][0]}"]
    total_life[1] += lifematch["#{min_to_max[-2][0]}"]
    total_life[2] += min_to_max.size - 3 >= 0 ? lifematch["#{min_to_max[-3][0]}"] : 0
    max = total_life[0]
    star_life[1] = star_life[2] = ""
    star_life[0] = "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />"

    if total_life[1] >= max
      max = total_life[1]
      star_life[0] = total_life[1] == total_life[0] ? "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />" : ""
      star_life[1] = "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />"
    end

    if total_life[2] >= max
      max = total_life[2]
      star_life[0] = total_life[2] == total_life[0] ? "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />" : ""
      star_life[1] = total_life[2] == total_life[1] ? "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />" : ""
      star_life[2] = "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />"
    end
  end

  # calculate Points of View totals for summary
  def self.calculateSummaryPointsofView(total_points, star_points, min_to_max, pointsofView, url_images)
    total_points[0] += pointsofView["#{min_to_max[-1][0]}"]
    total_points[1] += pointsofView["#{min_to_max[-2][0]}"]
    total_points[2] += min_to_max.size - 3 >= 0 ? pointsofView["#{min_to_max[-3][0]}"] : 0
    max = total_points[0]
    star_points[0] = "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />"
    star_points[1] = star_points[2] = ""

    if total_points[1] >= max
      max = total_points[1]
      star_points[0] = total_points[1] == total_points[0] ? "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />" : ""
      star_points[1] = "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />"
    end

    if total_points[2] >= max
      max = total_points[2]
      star_points[0] = total_points[2] == total_points[0] ? "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />" : ""
      star_points[1] = total_points[2] == total_points[1] ? "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />" : ""
      star_points[2] = "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />"
    end
  end

  # select best alternative
  def self.selectBestOption(total, alternativebestOption)
    temp = total.sort_by { |k, v| v } # sort the hash min to max
    temp_size = temp.size - 1
    tie = temp[temp_size][0].to_s
    alternativeSelected = temp[temp_size][0]
    (temp_size - 1).downto(0) do |i|
      if temp[i][1] == temp[temp_size][1]
        tie += ":#{temp[i][0]}"
        alternativeSelected = -1
        break
      end
    end
    alternativebestOption["alternativeSelected"] = alternativeSelected.to_i
    alternativebestOption["alternativesTie"] = tie
  end

  # calculate each tool weight
  def self.calculateWeights(decision_id, totalFactors, toolsweights, tools)
    if tools.include?("chk_selectedtools_mylifematch")
      lifeprofile_history = LsdLifeprofilehistory.getdecisionHistory(decision_id)
      g = lifeprofile_history.total_goals
      cs = lifeprofile_history.total_currentsituations
      fa = lifeprofile_history.total_activities

      temp = LsdDecisionmatchpersonality.list_all(decision_id)
      pt = temp.dmp_bestfit == 0 ? (temp.dmp_total).to_f : temp.dmp_bestfit.to_f

      toolsweights["goals"] = g
      toolsweights["situation"] = cs
      toolsweights["activities"] = fa
      toolsweights["personality"] = pt
      toolsweights["goals_ponderate"] = 100
      toolsweights["situation_ponderate"] = 100
      toolsweights["activities_ponderate"] = 100
      toolsweights["personality_ponderate"] = 100

      toolsweights["lifematch_txt"] = "Total de la vida"
    end
  end

  # Contains the weights in a table
  def self.weightsTable_lifematch(weights)
    # tool_factors_XX
    # ga: goals and activities
    # s: current situation
    # p: personality
    weights["ga_3_1"] = 8.10074074074074
    weights["ga_3_2"] = 8.10074074074074
    weights["ga_3_3"] = 8.56425925925926
    weights["ga_3_4"] = 8.56425925925926
    weights["ga_3_5"] = 9.02777777777778
    weights["ga_3_6"] = 9.02777777777778

    weights["ga_7_1"] = 7.42567901234568
    weights["ga_7_2"] = 7.42567901234568
    weights["ga_7_3"] = 7.85057098765432
    weights["ga_7_4"] = 7.85057098765432
    weights["ga_7_5"] = 8.27546296296296
    weights["ga_7_6"] = 8.27546296296296

    weights["ga_11_1"] = 6.75061728395062
    weights["ga_11_2"] = 6.75061728395062
    weights["ga_11_3"] = 7.13688271604938
    weights["ga_11_4"] = 7.13688271604938
    weights["ga_11_5"] = 7.52314814814815
    weights["ga_11_6"] = 7.52314814814815

    weights["ga_15_1"] = 6.07555555555556
    weights["ga_15_2"] = 6.07555555555556
    weights["ga_15_3"] = 6.42319444444444
    weights["ga_15_4"] = 6.42319444444444
    weights["ga_15_5"] = 6.77083333333333
    weights["ga_15_6"] = 6.77083333333333

    weights["s_3_1"] = 8.10074074074074
    weights["s_3_2"] = 8.56425925925926
    weights["s_3_3"] = 9.02777777777778

    weights["s_7_1"] = 7.42567901234568
    weights["s_7_2"] = 7.85057098765432
    weights["s_7_3"] = 8.27546296296296

    weights["s_11_1"] = 6.75061728395062
    weights["s_11_2"] = 7.13688271604938
    weights["s_11_3"] = 7.52314814814815

    weights["s_15_1"] = 6.07555555555556
    weights["s_15_2"] = 6.42319444444444
    weights["s_15_3"] = 6.77083333333333

    weights["p_3_1"] = 9.02777777777778
    weights["p_7_1"] = 8.27546296296296
    weights["p_11_1"] = 7.52314814814815
    weights["p_15_1"] = 6.77083333333333
    weights["p_3_0"] = weights["p_7_0"] = weights["p_11_0"] = weights["p_15_0"] = 0.0
  end

  # Retrieve decision type - checklist id
  def self.decisionChecklistId(decision)
    res = find_by_sql([ "SELECT lsd_checklist_id FROM lsd_decisions WHERE id = ? LIMIT 1", decision ])
    res[0].lsd_checklist_id
  end

  # Retrieve decision type - checklist id
  def self.decision_checklist_extern_resources(decision)
    joins("JOIN lsd_checklists CL ON CL.id = lsd_decisions.lsd_checklist_id")
      .where(id: decision)
      .select("CL.grydz_script")
      .limit(1)
      .first
  end


  # Public decisions
  def self.publicDecisions(locale, decisiontypesearch, decisionnametypesearch)
    decisiontypesearch = " AND D.lsd_checklist_id LIKE ?" unless decisiontypesearch.blank?
    decisionnametypesearch = " AND D.d_name LIKE ?" unless decisionnametypesearch.blank?

    find_by_sql([ "SELECT D.id, D.d_name, D.d_outcome, D.d_publisheddate, D.lsd_checklist_id, D.d_language, UP.up_publicname, A.da_name
      FROM lsd_decisions D, lsd_userprofiles UP, lsd_decisionalternatives A
      WHERE D.d_public = 1 AND D.d_language = ? AND D.lsd_users_id = UP.id AND D.d_bestoption = A.id
      ORDER BY D.d_publisheddate DESC", locale ])
  end

  def self.publicDecisions_homepage(locale)
    find_by_sql([ "SELECT D.id, D.d_name, D.d_publisheddate, D.lsd_checklist_id, D.d_language, UP.up_publicname, A.da_name
      FROM lsd_decisions D, lsd_userprofiles UP, lsd_decisionalternatives A
      WHERE D.d_public = 1 AND D.lsd_users_id = UP.id AND D.d_bestoption = A.id
      ORDER BY D.d_publisheddate DESC LIMIT 15" ])
  end

  def self.countbydecision_checklist(decision_name)
    name_en = decision_name[0].english
    name_es = decision_name[0].spanish
    find_by_sql([ "SELECT COUNT(lsd_decisions.d_name) AS total, lsd_decisions.d_name
      FROM lsd_decisions
      WHERE lsd_decisions.d_name LIKE ? OR lsd_decisions.d_name LIKE ?
      GROUP BY lsd_decisions.d_name", name_en, name_es ])
  end

  def self.countbydecision(decision_name)
    find_by_sql([ "SELECT COUNT(lsd_decisions.d_name) AS total, lsd_decisions.d_name
      FROM lsd_decisions
      WHERE lsd_decisions.d_name LIKE ?
      GROUP BY lsd_decisions.d_name", decision_name ])
  end

  # Get used checklists
  def self.decisionDecitionTypes(locale)
    find_by_sql([ "SELECT DISTINCT d_name AS d_name, lsd_checklist_id
      FROM lsd_decisions
      WHERE d_public = 1 AND d_bestoption_tie = 'foo' AND d_language = ? AND lsd_checklist_id != 0
      GROUP BY LOWER(d_name)
      ORDER BY LOWER(d_name)", locale ])
  end

  # Get decision information for action plan template
  def self.getForActionPlan(decision)
    temp = find_by_sql([ "SELECT D.d_name, D.d_objective, D.d_creationdate, D.d_bestoption
      FROM lsd_decisions D WHERE D.id = ? LIMIT 1", decision ])

    if temp[0].d_bestoption == -1 # There is a tie
      temp[0]
    else
      temp2 = find_by_sql([ "SELECT A.da_name FROM lsd_decisionalternatives A WHERE A.id = ? LIMIT 1", temp[0].d_bestoption ])
      temp[0][:da_name] = temp2[0].da_name
      temp[0]
    end
  end

  # Decision has action plan
  def self.updateActionPlan(decision)
    update_all("d_actionplan = 1", "id = ?", [ decision ])
  end

  # Flag=1: summary is blocked, user needs to complete the score factors
  # Flag=0: summary is un-blocked
  def self.updateFactorFlag(decision, flag)
    where(id: decision).update_all(d_factorflag: flag)
  end

  def self.mostselectedchecklists(locale)
    find_by_sql([ "SELECT DISTINCT lsd_decisions.lsd_checklist_id AS id, lsd_decisions.d_name AS name, d_completedate
      FROM lsd_decisions
      WHERE lsd_decisions.lsd_checklist_id <> '0' AND lsd_decisions.d_language = ?
      ORDER BY d_completedate DESC LIMIT 10", locale ])
  end

  def self.total_decisions_homepage
    find_by_sql("SELECT COUNT(lsd_decisions.id) AS total FROM lsd_decisions")[0]
  end

  # Updates for web services, jucachap
  def self.add_tool_off(decision)
    update_all([ "`d_selectedtools` = ?, `d_selectedtools_text` = ?, `d_seccioncreated` = ?",
      "id = ?" ],
      [ "chk_selectedtools_myscores", "chk_selectedtools_myscores", "1;1;1;0;0;0;0;0;0;0;0;0;0;;;;", decision ])
  end

  def self.update_seccion_and_comeback_off(seccion, comeback, decision)
    update_all([ "d_seccioncreated = ?, d_seccioncomeback = ?", "id = ?" ], [ seccion, comeback, decision ])
  end

  # All decisions made by iphone (webservices)
  def self.get_decisions_by_iphone
    where(d_iphone: 1)
  end

  def self.get_checklisttranslation_by_id(id)
    find_by_sql([ "SELECT `es-MX` AS `spanish`, `en-US` AS `english`
      FROM lsd_checklisttranslations
      WHERE lsd_checklisttranslations.id = ?", id ])
  end
end
