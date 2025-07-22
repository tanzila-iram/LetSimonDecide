class LsdDecision < ApplicationRecord
  require 'ostruct'
  attr_accessor :da_name
  attr_accessor :up_publicname
  acts_as_paranoid   # uses `deleted_at` by default

  belongs_to :lsd_user, class_name: "LsdUser", foreign_key: "lsd_users_id"
  belongs_to :lsd_checklist, foreign_key: :lsd_checklist_id, optional: true
  validates :d_name, presence: true


  has_many :lsd_decisionalternatives, class_name: "LsdDecisionalternative", foreign_key: "lsd_decisions_id", dependent: :destroy
  has_many :lsd_decisioncomments, class_name:"LsdDecisioncomment", foreign_key: "lsd_decisions_id", dependent: :destroy
  has_many :lsd_decisionfactors, class_name: "LsdDecisionfactor", foreign_key: "lsd_decisions_id", dependent: :destroy
  has_many :lsd_decisionlikes, foreign_key: "lsd_decisions_id", dependent: :destroy
  has_many :lsd_decisionlifematches, class_name: "LsdDecisionlifematch", foreign_key: "lsd_decisions_id", dependent: :destroy
  has_many :lsd_decisionscorefactors, class_name: "LsdDecisionscorefactor", foreign_key: "lsd_decisions_id", dependent: :destroy
  has_many :lsd_decisionpointofviews, class_name: "LsdDecisionpointofview", foreign_key: "lsd_decisions_id", dependent: :destroy
  has_many :lsd_decisionmatchsituations, class_name: "LsdDecisionmatchsituation", foreign_key: "lsd_decisions_id", dependent: :destroy
  has_many :lsd_decisionmatchactivities, class_name: "LsdDecisionmatchactivity", foreign_key: "lsd_decisions_id", dependent: :destroy
  has_many :lsd_decisionmatchpersonalities, foreign_key: "lsd_decisions_id", dependent: :destroy
  has_many :lsd_decisionmatchgoals, class_name: "LsdDecisionmatchgoal", foreign_key: "lsd_decisions_id", dependent: :destroy
  has_many :lsd_decisionactionplans, class_name: "LsdDecisionactionplan", foreign_key: 'lsd_decisions_id', dependent: :destroy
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

  # Deep‐clone this decision and all of its child records,
  
  def duplicate!
    self.class.transaction do
      # 1) Extract the “base” name by stripping any existing "COPY N –" prefix
      base_name = if (m = d_name.match(/^COPY\s+\d+\s+–(.+)$/))
                    m[1]
                  else
                    d_name
                  end
  
      # 2) Count how many existing copies we already have for that base_name
      #    Matches exactly: COPY <digits> –<BaseName>
      regex = "^COPY [0-9]+ –#{Regexp.escape(base_name)}$"
      existing_count = self.class.where("d_name REGEXP ?", regex).count
      copy_number    = existing_count + 1
  
      # 3) Clone the decision itself, assigning the new numbered name
      copy = dup
      copy.d_name         = "COPY #{copy_number} –#{base_name}"
      copy.d_completedate = DateTime.current
  
      # 3a) Ensure d_blocked is set to false on the copied record
      copy.d_blocked = false if copy.d_blocked
  
      copy.save!
  
      # 3b) Clone alternatives → alt_map
      alt_map = {}
      lsd_decisionalternatives.find_each do |alt|
        new_alt = alt.dup
        new_alt.lsd_decisions_id = copy.id
        new_alt.save!(validate: false)
        alt_map[alt.id] = new_alt.id
      end
  
      # 4) Clone factors → factor_map
      factor_map = {}
      lsd_decisionfactors.find_each do |fact|
        new_fact = fact.dup
        new_fact.lsd_decisions_id = copy.id
        new_fact.save!(validate: false)
        factor_map[fact.id] = new_fact.id
      end
  
      # 5a) Clone score‐factors (remap alt‐FK & factor‐IDs)
      lsd_decisionscorefactors.find_each do |sf|
        clone_sf = sf.dup
        clone_sf.lsd_decisions_id            = copy.id
        clone_sf.lsd_decisionalternatives_id = alt_map[sf.lsd_decisionalternatives_id]
  
        if sf.dsf_factorscores.present?
          clone_sf.dsf_factorscores = sf.dsf_factorscores
            .split(';')
            .map { |pair|
              old_f, score = pair.split(':', 2)
              new_f        = factor_map[old_f.to_i]
              "#{new_f}:#{score}"
            }
            .join(';')
        end
  
        clone_sf.save!(validate: false)
      end
  
      # 5b) Clone all other associations (except factors & score‐factors)
      [
        :lsd_decisionlifematches,
        :lsd_decisionmatchgoals,
        :lsd_decisionmatchsituations,
        :lsd_decisionmatchactivities,
        :lsd_decisionmatchpersonalities,
        :lsd_decisionpointofviews,
        :lsd_decisionactionplans,
        :lsd_decisioncomments,
        :lsd_decisionlikes
      ].each do |assoc_name|
        reflection = self.class.reflect_on_association(assoc_name)
        send(assoc_name).find_each do |child|
          clone_child = child.dup
          clone_child[reflection.foreign_key] = copy.id
  
          # — re-point the alternative FK if present —
          if clone_child.has_attribute?("lsd_decisionalternatives_id")
            clone_child.lsd_decisionalternatives_id =
              alt_map.fetch(child.lsd_decisionalternatives_id)
          elsif clone_child.has_attribute?("lsd_decisionalternative_id")
            clone_child.lsd_decisionalternative_id =
              alt_map.fetch(child.lsd_decisionalternative_id)
          end
  
          %w[dmg_alternativesmatch dms_alternativesmatch].each do |col|
            next unless clone_child.has_attribute?(col)
            old_ids = (child[col] || "").split(":").map(&:to_i)
            new_ids = old_ids.map { |old_id| alt_map.fetch(old_id) }
            clone_child[col] = new_ids.join(":")
          end
  
          # — copy any other belongs_to FKs unchanged —
          child.class.reflect_on_all_associations(:belongs_to).each do |b_ref|
            fk = b_ref.foreign_key.to_s
            next if fk == reflection.foreign_key.to_s
            next if %w[
              lsd_decisionalternatives_id
              lsd_decisionalternative_id
            ].include?(fk)
            clone_child[fk] = child[fk]
          end
  
          # skip validations so we don’t re-run presence checks
          clone_child.save!(validate: false)
        end
      end
  
      # 6) Copy summary/tool flags
      copy.update!(
        d_selectedtools:      d_selectedtools,
        d_selectedtools_text: d_selectedtools_text,
        d_bestoption:         d_bestoption,
        d_bestoption_tie:     d_bestoption_tie,
        d_seccioncreated:     d_seccioncreated,
        d_seccioncomeback:    d_seccioncomeback,
        d_newselectedtool:    d_newselectedtool
      )
  
      copy
    end
  end
  

  # For backwards compatibility
  def self.duplicatedecision(id, *_)
    find(id).duplicate!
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
  def self.simonBubble(user_id, importance, recommendedtool)
    style = LsdDecisionstyle.getdecisionstyle(user_id).to_s

    case importance
    when "opt_importance_very_important"
      case style
      when "opt_decisionstyle_analytical"
        recommendedtool["bubble"] = I18n.t("section.SimonBubble.decisiontool_analytical_veryimportant")
        recommendedtool["tool"] = "lifematch"
      when "opt_decisionstyle_balanced"
        recommendedtool["bubble"] = I18n.t("section.SimonBubble.decisiontool_balanced_veryimportant")
        recommendedtool["tool"] = "lifematch"
      when "opt_decisionstyle_intuitive"
        recommendedtool["bubble"] = I18n.t("section.SimonBubble.decisiontool_intuitive_veryimportant")
      else
        recommendedtool["bubble"] = "decisiontool_veryimportant"
      end

    when "opt_importance_important"
      case style
      when "opt_decisionstyle_analytical"
        recommendedtool["bubble"] = I18n.t("section.SimonBubble.decisiontool_analytical_important")
        recommendedtool["tool"] = "lifematch"
      when "opt_decisionstyle_balanced"
        recommendedtool["bubble"] = I18n.t("section.SimonBubble.decisiontool_balanced_important")
        recommendedtool["tool"] = "lifematch"
      when "opt_decisionstyle_intuitive"
        recommendedtool["bubble"] = I18n.t("section.SimonBubble.decisiontool_intuitive_important")
      else
        recommendedtool["bubble"] = "decisiontool_important"
      end

    when "opt_importance_somewhat_important"
      case style
      when "opt_decisionstyle_analytical"
        recommendedtool["bubble"] = I18n.t("section.SimonBubble.decisiontool_analytical_somewhatimportant")
        recommendedtool["tool"] = "pointsofview"
      when "opt_decisionstyle_balanced"
        recommendedtool["bubble"] = I18n.t("section.SimonBubble.decisiontool_balanced_somewhatimportant")
        recommendedtool["tool"] = "pointsofview"
      when "opt_decisionstyle_intuitive"
        recommendedtool["bubble"] = I18n.t("section.SimonBubble.decisiontool_intuitive_somewhatimportant")
        recommendedtool["tool"] = "pointsofview"
      else
        recommendedtool["bubble"] = "decisiontool_somewhatimportant"
        recommendedtool["tool"] = "pointsofview"
      end
    end
  end


  # Verify if Life Match is enabled
  def self.verifyLifematch(decisionid, hidden_tools, userid)
    @lifematch_tool = LsdLifeprofilehistory.getdecisionHistory(decisionid)
    @ds = LsdDecisionstyle.getresume_record(userid)

    hidden_tools["hide_scores"] = 0
    hidden_tools["hide_lifematch"] = 0
    hidden_tools["hide_pointofview"] = 0
    if(@lifematch_tool.goals.to_s == "" || @lifematch_tool.currentsituations.to_s == "" || @lifematch_tool.activities.to_s == "" || @lifematch_tool.personalitytype.to_s == "" || @ds.nil?)
      if(LsdGoal.count_records(userid)>0 && LsdCurrentsituation.count_records(userid)>0 && LsdPersonalitytype.count_records(userid)>0 && LsdFavoriteactivity.count_records(userid)>0 && !@ds.nil?)
        temp = Hash.new
        temp[:foo]="1"
        LsdLifeprofilehistory.updateHistory(userid, decisionid, temp)
      else
        hidden_tools["hide_lifematch"]=1
      end
    end
  end

  # Review all data for match life profile
  def self.verifyLifeMatch_data(decision)
    (LsdDecisionmatchgoal.existrecord_fordecision(decision) && LsdDecisionmatchsituation.existrecord_fordecision(decision) && LsdDecisionmatchpersonality.existrecord_fordecision(decision) && LsdDecisionmatchactivity.existrecord_fordecision(decision))
  end

  # Handle section comeback option
  def self.goto_url(seccioncomeback)
    if (seccioncomeback == "none")
      lsd_decisionalternatives_path + "/new"
    else
      seccioncomeback
    end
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

 #retrieve the alternative totals /  and factors total: total_factors
  def self.retrieveTotals(total, total_factors, actualfactors, factor_importance, total_s, total_m, total_p, name, decision, activetools)
    @toolsweights = Hash.new
    totalfactors = actualfactors.size
    LsdDecision.calculateWeights(decision,totalfactors,@toolsweights,activetools)

    if activetools.include?("chk_selectedtools_myscores")
      scoreFactors = LsdDecisionscorefactor.list_all(decision)
      if !scoreFactors.nil?
        i=55
        for alternative in scoreFactors do
            alternative_weight = (alternative.dsf_total.to_f/(totalfactors*(totalfactors+1)/2))/5 #ponderacion
            subtotal = (alternative_weight * @toolsweights["scores"])+(i*0.00000000000001)

            total["#{alternative.lsd_decisionalternatives_id}"] = total["#{alternative.lsd_decisionalternatives_id}"] + subtotal
            total_s["#{alternative.lsd_decisionalternatives_id}"] = subtotal #alternative_weight
            #allows check each value
          # total_s["#{alternative.lsd_decisionalternatives_id}_txt"] = "#{alternative.dsf_total} -- #{totalfactors*(totalfactors+1)/2} -- #{@toolsweights["scores"]} -- #{subtotal} -- #{alternative_weight}" #alternative_weight
            i+=1
        end
        total_s["percentage"] = @toolsweights["scores"]
        #for score factors detail
        if(total_factors.size>0)
          for factorlist in scoreFactors do
            factorscores = factorlist.dsf_factorscores.split ";"
            for factorscore in factorscores do
              factors_array = factorscore.split ":"
              if(actualfactors.include?(factors_array[0].to_i))
                total_factors["#{factorlist.lsd_decisionalternatives_id}_#{factors_array[0]}"] = factor_importance["#{factors_array[0]}"]*factors_array[1].to_i
                #total_factors["#{factors_array[0]}"] = total_factors["#{factors_array[0]}"] + (factors_array[1]=="" ? 0 : (factor_importance["#{factors_array[0]}"]*factors_array[1].to_i))
              end
            end
          end
        end #end if total_factors exist
      end #end score factors
    end #if tool is selected

    if activetools.include?("chk_selectedtools_mylifematch")
      lifeMatch = LsdDecisionlifematch.list_all(decision)
      if !lifeMatch.nil?
        for alternative in lifeMatch do
            subtotal_goals = (alternative.dlm_goals_total.to_f/@toolsweights["goals_ponderate"])*@toolsweights["goals"]
            subtotal_situation = (alternative.dlm_situation_total.to_f/@toolsweights["situation_ponderate"])*@toolsweights["situation"]
            subtotal_personality = (alternative.dlm_personality_total.to_f/@toolsweights["personality_ponderate"])*@toolsweights["personality"]
            subtotal_activities = (alternative.dlm_activities_total.to_f / @toolsweights["activities_ponderate"].to_f) * @toolsweights["activities"].to_f
            total["#{alternative.lsd_decisionalternative_id}"] = total["#{alternative.lsd_decisionalternative_id}"] + (subtotal_goals+subtotal_situation+subtotal_personality+subtotal_activities)
            total_m["#{alternative.lsd_decisionalternative_id}"] = subtotal_goals+subtotal_situation+subtotal_personality+subtotal_activities #alternative.dlm_goals_total.to_i+alternative.dlm_situation_total.to_i+alternative.dlm_personality_total.to_i+alternative.dlm_activities_total.to_i

            #store sub-tool totals
            total_m["#{alternative.lsd_decisionalternative_id}_goal"] = alternative.dlm_goals_total.to_i
            total_m["#{alternative.lsd_decisionalternative_id}_situation"] = alternative.dlm_situation_total.to_i
            total_m["#{alternative.lsd_decisionalternative_id}_personality"] = alternative.dlm_personality_total.to_i
            total_m["#{alternative.lsd_decisionalternative_id}_activity"] = alternative.dlm_activities_total.to_i

            total_m["#{alternative.lsd_decisionalternative_id}_goal_txt"] = "#{subtotal_goals}  #{@toolsweights["goals"]}" #alternative.dlm_goals_total.to_i
            total_m["#{alternative.lsd_decisionalternative_id}_situation_txt"] = "#{subtotal_situation}  #{@toolsweights["situation"]}" #alternative.dlm_situation_total.to_i
            total_m["#{alternative.lsd_decisionalternative_id}_personality_txt"] = "#{subtotal_personality}  #{@toolsweights["personality"]}" #alternative.dlm_personality_total.to_i
            total_m["#{alternative.lsd_decisionalternative_id}_activity_txt"] = "#{subtotal_activities}  #{@toolsweights["activities"]}" #alternative.dlm_activities_total.to_i
        end
        total_m["percentage"] =
        @toolsweights["goals"].to_f +
        @toolsweights["situation"].to_f +
        @toolsweights["activities"].to_f +
        @toolsweights["personality"].to_f

        total_m["lifematch"] = @toolsweights["lifematch_txt"]
      end  #end life match
    end #if tool is selected

    if activetools.include?("chk_selectedtools_mypointsofview")
      pointofView = LsdDecisionpointofview.list_all(decision)
      if !pointofView.nil?
        for alternative in pointofView do
            subtotal = (alternative.dpv_total.to_f/20)*@toolsweights["mypoints"]
            total["#{alternative.lsd_decisionalternatives_id}"] = total["#{alternative.lsd_decisionalternatives_id}"] + subtotal
            total_p["#{alternative.lsd_decisionalternatives_id}"] = subtotal #alternative.dpv_total.to_i
            #total_p["#{alternative.lsd_decisionalternatives_id}_txt"] = "#{alternative.dpv_total}--#{@toolsweights["mypoints"]}" #alternative.dpv_total.to_i

            #store point of view totals
            points = alternative.dpv_match.split ":"

            total_p["#{alternative.lsd_decisionalternatives_id}_facts"] = (points.include?("facts")?5:0)
            total_p["#{alternative.lsd_decisionalternatives_id}_feelings"] = (points.include?("feelings")?5:0)
            total_p["#{alternative.lsd_decisionalternatives_id}_pessimistic"] = (points.include?("pessimistic")?5:0)
            total_p["#{alternative.lsd_decisionalternatives_id}_optimistic"] = (points.include?("optimistic")?5:0)
        end
      end #end points of view
      total_p["percentage"] = @toolsweights["mypoints"]
    end #if tool is selected
  end #end def

  def summary_scores
    tools = d_selectedtools_text.to_s.split(",")
    alternatives = lsd_decisionalternatives.index_by(&:id)
    factors = lsd_decisionfactors
    Rails.cache.fetch(["decision_summary", id, d_completedate, tools], expires_in: 12.hours) do
      total = Hash.new(0.0)
      factors_score = Hash.new(0.0)
      lifematch = Hash.new(0.0)
      pointsofview = Hash.new(0.0)
      importance_factor = factors.index_by(&:id).transform_values(&:df_importance)

      actual_factor_ids = factors.pluck(:id)

      LsdDecision.retrieveTotals(
        total, {}, actual_factor_ids, importance_factor,
        factors_score, lifematch, pointsofview,
        alternatives.transform_values(&:da_name), id, tools
      )

      total_sorted = total.transform_values(&:to_f).sort_by { |_, v| -v }

      total_sorted.map do |alt_id, total_score|
        alt_name = alternatives[alt_id.to_i]&.da_name || "Unknown Alternative"

        {
          name: alt_name,
          total: total_score.round(2),
          scores: tools.include?('chk_selectedtools_myscores') ? factors_score[alt_id].to_f.round(2) : nil,
          lifematch: tools.include?('chk_selectedtools_mylifematch') ? lifematch[alt_id].to_f.round(2) : nil,
          pointsofview: tools.include?('chk_selectedtools_mypointsofview') ? pointsofview[alt_id].to_f.round(2) : nil
        }
      end
    end
  end

  # calculate score totals for summary
  def self.calculateSummaryScores(total_scores,star_scores,min_to_max,factorsScore,factorsSort,url_images)
    total_scores[0] += factorsScore["#{min_to_max[min_to_max.size-1][0]}"]
    total_scores[1] += factorsScore["#{min_to_max[min_to_max.size-2][0]}"]
    total_scores[2] += (min_to_max.size-3 >= 0 ? factorsScore["#{min_to_max[min_to_max.size-3][0]}"] : 0)
    max = total_scores[0]
    star_scores[1] = star_scores[2] = ""
    star_scores[0] = ActionController::Base.helpers.image_tag('small_red_star.gif', width: 15, height: 15, border: 0)
    if total_scores[1]>=max
      max = total_scores[1]
      star_scores[0] = (total_scores[1]==total_scores[0])? ActionController::Base.helpers.image_tag('small_red_star.gif', width: 15, height: 15, border: 0):""
      star_scores[1] = ActionController::Base.helpers.image_tag('small_red_star.gif', width: 15, height: 15, border: 0)
    end
    if total_scores[2]>=max
      max = total_scores[2]
      star_scores[0] = (total_scores[2]==total_scores[0])? ActionController::Base.helpers.image_tag('small_red_star.gif', width: 15, height: 15, border: 0):""
      star_scores[1] = (total_scores[2]==total_scores[1])? ActionController::Base.helpers.image_tag('small_red_star.gif', width: 15, height: 15, border: 0):""
      star_scores[2] = ActionController::Base.helpers.image_tag('small_red_star.gif', width: 15, height: 15, border: 0)
    end
  end

  # calculate life match totals for summary
  def self.calculateSummaryLifeMatch(total_life, star_life, min_to_max, lifematch, url_images)
    red_star = ActionController::Base.helpers.image_tag('small_red_star.gif', width: 15, height: 15, border: 0)
    
    # Safe addition with nil checks - convert nil to 0
    total_life[0] += (lifematch["#{min_to_max[min_to_max.size-1][0]}"] || 0).to_f
    total_life[1] += (lifematch["#{min_to_max[min_to_max.size-2][0]}"] || 0).to_f
    total_life[2] += (min_to_max.size-3 >= 0 ? (lifematch["#{min_to_max[min_to_max.size-3][0]}"] || 0).to_f : 0)
    
    max = total_life[0]
    star_life[1] = star_life[2] = ""
    star_life[0] = ActionController::Base.helpers.image_tag('small_red_star.gif', width: 15, height: 15, border: 0)
    
    if total_life[1] >= max
      max = total_life[1]
      star_life[0] = (total_life[1] == total_life[0]) ? ActionController::Base.helpers.image_tag('small_red_star.gif', width: 15, height: 15, border: 0) : ""
      star_life[1] = ActionController::Base.helpers.image_tag('small_red_star.gif', width: 15, height: 15, border: 0)
    end
    
    if total_life[2] >= max
      max = total_life[2]
      star_life[0] = (total_life[2] == total_life[0]) ? ActionController::Base.helpers.image_tag('small_red_star.gif', width: 15, height: 15, border: 0) : ""
      star_life[1] = (total_life[2] == total_life[1]) ? ActionController::Base.helpers.image_tag('small_red_star.gif', width: 15, height: 15, border: 0) : ""
      star_life[2] = ActionController::Base.helpers.image_tag('small_red_star.gif', width: 15, height: 15, border: 0)
    end
  end


  # calculate Points of View totals for summary
  def self.calculateSummaryPointsofView(total_points,star_points,min_to_max,pointsofView,url_images)
    red_star = ActionController::Base.helpers.image_tag('small_red_star.gif', width: 15, height: 15, border: 0)
    total_points[0] += pointsofView["#{min_to_max[min_to_max.size-1][0]}"]
    total_points[1] += pointsofView["#{min_to_max[min_to_max.size-2][0]}"]
    total_points[2] +=(min_to_max.size-3 >= 0 ? pointsofView["#{min_to_max[min_to_max.size-3][0]}"] : 0)
    max = total_points[0]
    star_points[0] = ActionController::Base.helpers.image_tag('small_red_star.gif', width: 15, height: 15, border: 0)
    star_points[1] = star_points[2] = ""
    if total_points[1]>=max
      max = total_points[1]
      star_points[0] = (total_points[1]==total_points[0])? ActionController::Base.helpers.image_tag('small_red_star.gif', width: 15, height: 15, border: 0):""
      star_points[1] = ActionController::Base.helpers.image_tag('small_red_star.gif', width: 15, height: 15, border: 0)
    end
    if total_points[2]>=max
      max = total_points[2]
      star_points[0] = (total_points[2]==total_points[0])? ActionController::Base.helpers.image_tag('small_red_star.gif', width: 15, height: 15, border: 0):""
      star_points[1] = (total_points[2]==total_points[1])? ActionController::Base.helpers.image_tag('small_red_star.gif', width: 15, height: 15, border: 0):""
      star_points[2] = ActionController::Base.helpers.image_tag('small_red_star.gif', width: 15, height: 15, border: 0)
    end
  end

  # select best alternative
  def self.selectBestOption(total, alternative_best_option)
    # Clean up the values before sorting to handle NaN, Infinity, and very small numbers
    cleaned_total = {}
    total.each do |key, value|
      # Convert to float and handle edge cases
      clean_value = value.to_f
      
      # Handle NaN, Infinity, and extremely small numbers
      if clean_value.nan?
        clean_value = 0.0
      elsif clean_value.infinite?
        clean_value = clean_value > 0 ? Float::MAX : -Float::MAX
      elsif clean_value.abs < 1e-12  # Very small numbers close to zero
        clean_value = 0.0
      end
      
      cleaned_total[key] = clean_value
    end
    
    # Sort the cleaned values
    sorted = cleaned_total.sort_by { |_, v| v } # Sort from min to max
    last_index = sorted.size - 1
    max_value = sorted[last_index][1]
    tie_keys = [sorted[last_index][0]]
    selected_alternative = sorted[last_index][0]
    
    # Define a small epsilon for floating-point comparison
    epsilon = 1e-10
    
    (last_index - 1).downto(0) do |i|
      # Use epsilon-based comparison instead of exact equality
      if (sorted[i][1] - max_value).abs <= epsilon
        tie_keys << sorted[i][0]
        selected_alternative = -1
      else
        # Since we're going from highest to lowest, we can break here
        # as soon as we find a value that's not tied
        break
      end
    end
    
    alternative_best_option["alternativeSelected"] = selected_alternative.to_i
    alternative_best_option["alternativesTie"] = tie_keys.map(&:to_s).join(":")
  end

  # calculate each tool weight
  def self.calculateWeights(decision_id,totalFactors,toolsweights,tools)
    if tools.include?("chk_selectedtools_mylifematch")
      lifeprofile_history=LsdLifeprofilehistory.getdecisionHistory(decision_id)
      g = lifeprofile_history.total_goals
      cs = lifeprofile_history.total_currentsituations
      fa = lifeprofile_history.total_activities
  
      temp = LsdDecisionmatchpersonality.list_all(decision_id)
      pt = temp.dmp_bestfit == 0 ? (temp.dmp_goodfit == 0 ? 0:1):1 #if any one !=0 then pt=>1
  
      toolsweights["goals_ponderate"]=g*(g+1)/2
      toolsweights["situation_ponderate"]=cs*(cs+1)/2
      toolsweights["activities_ponderate"]=fa*(fa+1)/2
      toolsweights["personality_ponderate"]=3.0
    else
      toolsweights["goals"]=0.0
      toolsweights["situation"]=0.0
      toolsweights["activities"]=0.0
      toolsweights["personality"]=0.0
      toolsweights["goals_ponderate"]=1.0
      toolsweights["situation_ponderate"]=1.0
      toolsweights["activities_ponderate"]=1.0
      toolsweights["personality_ponderate"]=1.0
    end
  
    @weights = Hash.new
    LsdDecision.weightsTable_lifematch(@weights)
    
    #my scores tool : consider the use of my life profile tool
    if tools.include?("chk_selectedtools_myscores")
      if tools.include?("chk_selectedtools_mylifematch") || tools.include?("chk_selectedtools_mypointsofview")
          if totalFactors>0 && totalFactors<=3
            toolsweights["scores"]=33.3333333333333
            if tools.include?("chk_selectedtools_mylifematch")
              toolsweights["goals"]=@weights["ga_3_#{g}"]
              toolsweights["situation"]=@weights["s_3_#{cs}"]
              toolsweights["activities"]=@weights["ga_3_#{fa}"]
              toolsweights["personality"]=@weights["p_3_#{pt}"]
            else
              toolsweights["scores"]=44.3333333333333
            end
          else
            if totalFactors <=7
              toolsweights["scores"]=38.8888888888889
              if tools.include?("chk_selectedtools_mylifematch")
                toolsweights["goals"]=@weights["ga_7_#{g}"]
                toolsweights["situation"]=@weights["s_7_#{cs}"]
                toolsweights["activities"]=@weights["ga_7_#{fa}"]
                toolsweights["personality"]=@weights["p_7_#{pt}"]
              else
                toolsweights["scores"]=50.7704166666667
              end
            else
              if totalFactors <=11
                toolsweights["scores"]=44.4444444444444
                if tools.include?("chk_selectedtools_mylifematch")
                  toolsweights["goals"]=@weights["ga_11_#{g}"]
                  toolsweights["situation"]=@weights["s_11_#{cs}"]
                  toolsweights["activities"]=@weights["ga_11_#{fa}"]
                  toolsweights["personality"]=@weights["p_11_#{pt}"]
                else
                  toolsweights["scores"]=56.7888888888889
                end
              else #12 to 15 factors
                toolsweights["scores"]=50.0
                if tools.include?("chk_selectedtools_mylifematch")
                  toolsweights["goals"]=@weights["ga_15_#{g}"]
                  toolsweights["situation"]=@weights["s_15_#{cs}"]
                  toolsweights["activities"]=@weights["ga_15_#{fa}"]
                  toolsweights["personality"]=@weights["p_15_#{pt}"]
                else
                  toolsweights["scores"]=62.49875
                end
              end #end 12 to 15 factors
            end #end <=7
          end #end <=3
      else #only my scores are selected
        toolsweights["scores"]=100.0
      end
    else #no my scores tool
      toolsweights["scores"]=0.0
      if tools.include?("chk_selectedtools_mylifematch")
          toolsweights["goals"]=@weights["ga_3_#{g}"]
          toolsweights["situation"]=@weights["s_3_#{cs}"]
          toolsweights["activities"]=@weights["ga_3_#{fa}"]
          toolsweights["personality"]=@weights["p_3_#{pt}"]
      end
    end
    
    # Always calculate lifematch total - FIX FOR THE NIL ERROR
    toolsweights["lifematch"] =
    (toolsweights["goals"] || 0.0).to_f +
    (toolsweights["situation"] || 0.0).to_f +
    (toolsweights["personality"] || 0.0).to_f +
    (toolsweights["activities"] || 0.0).to_f
  
    #always my points of view has the rest of the percentage
    if tools.include?("chk_selectedtools_mypointsofview")
      toolsweights["mypoints"]=100.0-(toolsweights["lifematch"]+toolsweights["scores"])
    else
      toolsweights["mypoints"]=0.0
      if tools.include?("chk_selectedtools_mylifematch") && tools.include?("chk_selectedtools_myscores")
         # Additional safety check to prevent division by zero and nil values
         if toolsweights["lifematch"] != 0.0 && !toolsweights["lifematch"].nil?
           # Ensure all individual weights are not nil before division
           toolsweights["goals"] = (toolsweights["goals"] || 0.0).to_f
           toolsweights["situation"] = (toolsweights["situation"] || 0.0).to_f
           toolsweights["activities"] = (toolsweights["activities"] || 0.0).to_f
           toolsweights["personality"] = (toolsweights["personality"] || 0.0).to_f
           toolsweights["scores"] = (toolsweights["scores"] || 0.0).to_f
           
           toolsweights["scores"]=toolsweights["scores"]+(toolsweights["scores"]/(toolsweights["scores"]+toolsweights["lifematch"]))*(100.0-(toolsweights["scores"]+toolsweights["lifematch"]))
  
           toolsweights["goals"]=toolsweights["goals"]/toolsweights["lifematch"]*(100.0-toolsweights["scores"])
           toolsweights["situation"]=toolsweights["situation"]/toolsweights["lifematch"]*(100.0-toolsweights["scores"])
           toolsweights["activities"]=toolsweights["activities"]/toolsweights["lifematch"]*(100.0-toolsweights["scores"])
           toolsweights["personality"]=toolsweights["personality"]/toolsweights["lifematch"]*(100.0-toolsweights["scores"])
  
           toolsweights["lifematch"] = toolsweights["goals"]+toolsweights["situation"]+toolsweights["personality"]+toolsweights["activities"]
         end
      end
    end
  
    #only my life profile tool
    if(toolsweights["mypoints"]==0.0 && toolsweights["scores"]==0.0)
      if toolsweights["lifematch"] != 0.0 && !toolsweights["lifematch"].nil?  # Additional safety check
        # Ensure variables are available for this section
        if tools.include?("chk_selectedtools_mylifematch")
          toolsweights["goals"]=@weights["ga_3_#{g}"]/toolsweights["lifematch"]*100.0
          toolsweights["situation"]=@weights["s_3_#{cs}"]/toolsweights["lifematch"]*100.0
          toolsweights["activities"]=@weights["ga_3_#{fa}"]/toolsweights["lifematch"]*100.0
          toolsweights["personality"]=@weights["p_3_#{pt}"]/toolsweights["lifematch"]*100.0
          toolsweights["lifematch"] = toolsweights["goals"]+toolsweights["situation"]+toolsweights["personality"]+toolsweights["activities"]
        end
      end
    end
  
  end


  # Contains the weights in a table
  def self.weightsTable_lifematch(weights)
    # Goals and Activities (ga)
    %w[3 7 11 15].each do |factor_count|
      values = case factor_count
               when "3"  then [8.10074074074074, 8.10074074074074, 8.56425925925926, 8.56425925925926, 9.02777777777778, 9.02777777777778]
               when "7"  then [7.42567901234568, 7.42567901234568, 7.85057098765432, 7.85057098765432, 8.27546296296296, 8.27546296296296]
               when "11" then [6.75061728395062, 6.75061728395062, 7.13688271604938, 7.13688271604938, 7.52314814814815, 7.52314814814815]
               when "15" then [6.07555555555556, 6.07555555555556, 6.42319444444444, 6.42319444444444, 6.77083333333333, 6.77083333333333]
               end
      values.each_with_index do |val, i|
        weights["ga_#{factor_count}_#{i + 1}"] = val
      end
    end

    # Current Situation (s)
    {
      "3"  => [8.10074074074074, 8.56425925925926, 9.02777777777778],
      "7"  => [7.42567901234568, 7.85057098765432, 8.27546296296296],
      "11" => [6.75061728395062, 7.13688271604938, 7.52314814814815],
      "15" => [6.07555555555556, 6.42319444444444, 6.77083333333333]
    }.each do |factor_count, values|
      values.each_with_index do |val, i|
        weights["s_#{factor_count}_#{i + 1}"] = val
      end
    end

    # Personality (p)
    {
      "3_1"  => 9.02777777777778,
      "7_1"  => 8.27546296296296,
      "11_1" => 7.52314814814815,
      "15_1" => 6.77083333333333,
      "3_0"  => 0.0,
      "7_0"  => 0.0,
      "11_0" => 0.0,
      "15_0" => 0.0
    }.each do |key, val|
      weights["p_#{key}"] = val
    end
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
    find_by_sql([ "SELECT D.*, UP.up_publicname, A.da_name
      FROM lsd_decisions D
      JOIN lsd_userprofiles UP ON D.lsd_users_id = UP.id
      JOIN lsd_decisionalternatives A ON D.d_bestoption = A.id
      WHERE D.d_public = 1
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
    find_by_sql([ "
      SELECT LOWER(d_name) AS d_name, MIN(lsd_checklist_id) AS lsd_checklist_id
      FROM lsd_decisions
      WHERE d_public = 1
        AND d_bestoption_tie = 'foo'
        AND d_language = ?
        AND lsd_checklist_id != 0
      GROUP BY LOWER(d_name)
      ORDER BY LOWER(d_name)
    ", locale ])
  end
  

  def self.getForActionPlan(decision)
    decision = LsdDecision.find_by(id: decision)
    return nil unless decision
  
    if decision.d_bestoption == -1
      decision
    else
      alternative = LsdDecisionalternative.find_by(id: decision.d_bestoption)
      decision.define_singleton_method(:da_name) { alternative&.da_name }
      decision
    end
  end



  # Decision has action plan
  def self.updateActionPlan(decision)
    where(id: decision).update_all(d_actionplan: 1)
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

  # Allow Ransack search on these attributes
  def self.ransackable_attributes(auth_object = nil)
    %w[
      id
      lsd_users_id
      lsd_checklist_id
      d_language
      d_name
      d_objective
      d_importance
      d_creationdate
      d_completedate
      d_public
      d_publisheddate
      d_selectedtools
      d_selectedtools_text
      d_outcome
      d_bestoption
      d_bestoption_tie
      d_useragree
      d_actionplan
      d_seccioncomeback
      d_seccioncreated
      d_newselectedtool
      d_factorflag
      d_blocked
      d_comments
      d_iphone
    ]
  end
  # Allow Ransack search on these associations
  def self.ransackable_associations(auth_object = nil)
    ["lsd_user"]
  end

end
