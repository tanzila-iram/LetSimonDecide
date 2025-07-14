class LsdDecisionalternativesController < ApplicationController
  before_action :verify_user
  protect_from_forgery except: [ :create, :update, :destroy ]
  # before_action :set_decisionalternative, only: [:edit, :update]

  # GET /lsd_decisionalternatives
  def index
    redirect_to root_path
  end

  # GET /lsd_decisionalternatives/1
  def show
    redirect_to root_path
  end

  # GET /lsd_decisionalternatives/new

  def new
    @lsd_decision = LsdDecision.new
    if LsdDecisionalternative.count_records(session[:user_decision]) > 0
      redirect_to lsd_decisionalternatives_path+"/#{session[:user_decision]}/edit"
    else
      require "rexml/document"

      @user_login = session[:user_login]
      @decision_name = session[:user_decisionName]
      @decisionId = session[:user_decision]

      checklist = LsdDecision.decisionChecklistId(@decisionId)

      @help_alternatives = nil
      @locale=session[:locale]
      if checklist > 0 && LsdChecklist.has_alternative(checklist)
        @help_alternatives = LsdAlternative
          .where(lsd_checklists_id: checklist, status: "1")
          .order(Arel.sql("`#{@locale}` ASC"))
      end      

      @lsd_decisionalternative = LsdDecisionalternative.new
      @simonBubbleSays = I18n.t("section.SimonBubble.alternatives_new")

      # J query validation form id
      @jQuery = "new_lsd_decisionalternative"

      @hidden_tools = Hash.new
      LsdDecision.hide_tools(@decisionId, @hidden_tools)

      @result_set = REXML::Document.new()

      # jucachap (edited by)
      if checklist.to_i == 0 # cuando el id del checklist es cero se hace la busqueda solo por google con el nombre de la decision
        patron_google = @decisionName
      else # se hace la busqueda usando los patrones establecidos en checklisttranslation (patterns)
        patron_google = LsdChecklist.google(checklist, session[:locale])
        patron_google = @decisionName if patron_google.to_s == "foo" || patron_google.to_s == ""

        patron = LsdChecklist.wiki(checklist, session[:locale])
        if patron.to_s != "foo" && patron.to_s != ""
          xml_result_set = Net::HTTP.get_response(URI("http://en.wikipedia.org/w/api.php?action=opensearch&search=Duke_Yale&format=xml"))
          @result_set = REXML::Document.new(xml_result_set.body)
        end
      end

      @wikititles = Array.new
      @wikidescriptions = Array.new
      @wikiurl = Array.new

      respond_to do |format|
        format.html # new.html.erb
      end
    end # end if alternatives exist
  end

  # GET /lsd_decisionalternatives/1/edit
  def edit
    @lsd_decisionalternative = LsdDecisionalternative.list_all(session[:user_decision]) # for put form
    @user_login = session[:user_login]
    @decision_name = session[:user_decisionName]
    @decisionId = session[:user_decision]
    @simonBubbleSays = I18n.t("section.SimonBubble.alternatives_edit")

    @jQuery = "edit_lsd_decisionalternative_#{@decisionId}"

    @locale=session[:locale]
    checklist = LsdDecision.decisionChecklistId(@decisionId)
    @help_alternatives = nil
    @locale=session[:locale]
    @help_alternatives = if checklist > 0 && LsdChecklist.has_alternative(checklist)
      LsdAlternative.where(lsd_checklists_id: checklist, status: "1")
    end
    @hidden_tools = Hash.new
    LsdDecision.hide_tools(@decisionId, @hidden_tools)
    @back_url = lsd_decisions_path+"/new/tools"


      # ✅ Replacing REXML with Nokogiri
      @result_set = Nokogiri::XML::Document.new

    # jucachap (edited by)
    if checklist.to_i == 0 # cuando el id del checklist es cero se hace la busqueda solo por google con el nombre de la decision
      patron_google = @decisionName
    else # se hace la busqueda usando los patrones establecidos en checklisttranslation (patterns)
      patron_google = LsdChecklist.google(checklist, session[:locale])
      patron_google = @decisionName if patron_google.to_s == "foo" || patron_google.to_s == ""

      patron = LsdChecklist.wiki(checklist, session[:locale])
      if patron.to_s != "foo" && patron.to_s != ""

        xml_result_set = Net::HTTP.get_response(URI("http://#{@locale.to_s.split("-")[0]}.wikipedia.org/w/api.php?action=opensearch&search=#{patron.gsub(' ', '_').gsub('¿', '')}&format=xml"))

        # ✅ Use Nokogiri instead of REXML
        @result_set = Nokogiri::XML(xml_result_set.body)
      end
    end

    @wikititles = Array.new
    @wikidescriptions = Array.new
    @wikiurl = Array.new
  end # end def edit

  # POST /lsd_decisionalternatives
  def create
    @user_decision = session[:user_decision]
    
    # Filter out blank alternatives and check if user has added at least 2 alternatives
    valid_alternatives = lsd_decisionalternative_params[:da_names].reject(&:blank?)
    
    if valid_alternatives.length < 2
      flash[:alert] = "Please add at least 2 alternatives to proceed."
      redirect_to new_lsd_decisionalternative_path and return
    end
  
    begin
      ActiveRecord::Base.transaction do
        valid_alternatives.each_with_index do |name, index|
          alternative = LsdDecisionalternative.create!(
            lsd_decisions_id: @user_decision,
            lsd_alternatives_id: lsd_decisionalternative_params[:alternative_lists][index],
            da_name: name
          )
          
          LsdDecisionalternative.insert_alternative_life_match(alternative.id, @user_decision)
        end
      end
  
      # Update session navigation
      session[:user_decisionNavigation][2] = 1
      LsdDecision.updateSectionCreated(session[:user_decisionNavigation], @user_decision)
      
      @hidden_tools = {}
      LsdDecision.hide_tools(session[:user_decision], @hidden_tools)
      
      # Handle redirect logic
      if params[:comeback] == "1"
        LsdDecision.update_comeback("'lsd_decisionalternatives'", session[:user_decision])
        redirect_to lsd_decisions_path
      else
        redirect_path = if @hidden_tools["hide_scores"] == 0
                          LsdDecision.update_comeback("'lsd_decisionfactors'", session[:user_decision])
                          new_lsd_decisionfactor_path
                        elsif @hidden_tools["hide_lifematch"].zero?
                          if LsdDecisionmatchgoal.count_records(session[:user_decision]).positive?
                            matchgoals = LsdDecisionmatchgoal.list_all(session[:user_decision])
                            edit_lsd_decisionmatchgoal_path(matchgoals.first[:lsd_goals_id])
                          else
                            LsdDecision.update_comeback("'lsd_decisionmatchgoals'", session[:user_decision])
                            new_lsd_decisionmatchgoal_path
                          end
                        elsif LsdDecisionpointofview.count_records(session[:user_decision]).positive?
                          edit_lsd_decisionpointofview_path(session[:user_decision])
                        else
                          LsdDecision.update_comeback("'lsd_decisionpointofviews'", session[:user_decision])
                          new_lsd_decisionpointofview_path
                        end
        redirect_to redirect_path
      end
      
    rescue ActiveRecord::RecordInvalid => e
      flash[:alert] = "Error creating alternatives: #{e.message}"
      redirect_to new_lsd_decisionalternative_path
    end
  end
  
  # PATCH/PUT /lsd_decisionalternatives/1
  def update
    begin
      # Fetch existing alternatives from the database
      existing_alternatives = LsdDecisionalternative.list_all(session[:user_decision]).index_by(&:id)
      
      # Extract submitted params
      alternative_ids = params[:lsd_decisionalternative][:alternative_ids] || []
      alternative_names = params[:lsd_decisionalternative][:da_names] || []
      
      # Filter out blank alternatives and check if user has at least 2 alternatives
      valid_alternative_names = alternative_names.reject(&:blank?)
      
      if valid_alternative_names.length < 2
        flash[:alert] = "Please add at least 2 alternatives to proceed."
        redirect_to edit_lsd_decisionalternative_path(session[:user_decision]) and return
      end
      
      ActiveRecord::Base.transaction do
        added_alternatives = []
        updated_alternatives = []
        removed_alternatives = existing_alternatives.dup
        
        alternative_ids.each_with_index do |alt_id, index|
          alt_name = alternative_names[index]&.strip
          
          # Skip empty alternative names
          next if alt_name.blank?
          
          if alt_id.present? && alt_id.to_i > 0
            alt_id = alt_id.to_i
            if existing_alternatives.key?(alt_id)
              alternative = existing_alternatives[alt_id]
              if alternative.da_name != alt_name
                # The name has changed, update it
                updated_alternatives << { old: alternative.da_name, new_name: alt_name }
                alternative.update!(da_name: alt_name)
              end
              # Keep track of processed alternatives so they are not removed
              removed_alternatives.delete(alt_id)
            end
          else
            # This is a new alternative (no ID provided)
            added_alternatives << alt_name
            LsdDecisionalternative.create!(
              lsd_decisions_id: params[:id], 
              da_name: alt_name, 
              lsd_alternatives_id: 0
            )
          end
        end
        
        # Calculate remaining alternatives after removal
        remaining_count = existing_alternatives.size - removed_alternatives.size + added_alternatives.size
        
        # Prevent having less than 2 alternatives after removal
        if remaining_count < 2
          flash[:alert] = "Please add at least 2 alternatives to proceed."
          redirect_to edit_lsd_decisionalternative_path(session[:user_decision]) and return
        end
        
        # Remove alternatives that were not included in the params
        removed_alternatives.each_value(&:destroy) if removed_alternatives.present?
      end
      
      # Handle redirect logic
      if params[:comeback] == "1"
        LsdDecision.update_comeback("'lsd_decisionalternatives'", session[:user_decision])
        redirect_to lsd_decisions_path
      else
        @hidden_tools = {}
        LsdDecision.hide_tools(session[:user_decision], @hidden_tools)
        
        if @hidden_tools["hide_scores"] == 0 # user selects scores tool
          LsdDecision.update_comeback("'lsd_decisionfactors'", session[:user_decision]) # come back to the next step
          if LsdDecisionfactor.count_records(session[:user_decision]) > 0
            redirect_to "#{lsd_decisionfactors_path}/#{session[:user_decision]}/edit"
          else
            redirect_to "#{lsd_decisionfactors_path}/new"
          end
        else
          if @hidden_tools["hide_lifematch"] == 0 # life match tool enabled
            if LsdDecisionmatchgoal.count_records(session[:user_decision]) > 0
              matchgoals = LsdDecisionmatchgoal.list_all(session[:user_decision])
              redirect_to edit_lsd_decisionmatchgoal_path(matchgoals[0][:lsd_goals_id])
            else
              LsdDecision.update_comeback("'lsd_decisionmatchgoals'", session[:user_decision])
              redirect_to new_lsd_decisionmatchgoal_path
            end
          else # life match tool disabled
            # the last option tool is points of view
            if LsdDecisionpointofview.count_records(session[:user_decision]) > 0
              redirect_to edit_lsd_decisionpointofview_path(session[:user_decision])
            else
              LsdDecision.update_comeback("'lsd_decisionpointofviews'", session[:user_decision])
              redirect_to new_lsd_decisionpointofview_path
            end
          end
        end
      end
      
    rescue ActiveRecord::RecordInvalid => e
      flash[:alert] = "Error updating alternatives: #{e.message}"
      redirect_to edit_lsd_decisionalternative_path(session[:user_decision])
    end
  end

  # DELETE /lsd_decisionalternatives/1
  def destroy
    lsd_decisionalternative = LsdDecisionalternative.find_by(id: params[:id])

    if lsd_decisionalternative
      lsd_decisionalternative.destroy
      LsdDecision.removeSelectedAlternative(session[:user_decision], params[:id])
    end

    respond_to do |format|
      format.html { redirect_to edit_lsd_decisionalternative_path(session[:user_decision]) }
      format.json { render json: json_result }
    end
  end

  private

  def lsd_decisionalternative_params
    # params.require(:lsd_decisionalternative).permit(:lsd_decisions_id, :da_name, :lsd_alternatives_id)
    params.require(:lsd_decisionalternative).permit(:comeback, :count_alternatives, da_names: [], alternative_lists: [])
  end

  # def set_decisionalternative
  #   @lsd_decisionalternative = LsdDecisionalternative.find(params[:id])
  # end


  def verify_user
    # Assuming this method checks user session and redirects accordingly
  end

  def setup_new_alternative
    @user_login = session[:user_login]
    @decision_name = session[:user_decisionName]
    @decision_id = session[:user_decision]
    checklist = LsdDecision.decisionChecklistId(@decision_id)

    @help_alternatives = if checklist > 0 && LsdChecklist.has_alternative(checklist)
                           LsdAlternative.where(lsd_checklists_id: checklist, status: "1")
    end

    @lsd_decisionalternative = LsdDecisionalternative.new
    @simon_bubble_says = "alternatives_new"
    @jQuery = "new_lsd_decisionalternative"
    # @hidden_tools = LsdDecision.hidden_tools(@decision_id)

    # setup_search_results(checklist)

    respond_to do |format|
      format.html
    end
  end

  def setup_edit_alternative
    @lsd_decisionalternative = LsdDecisionalternative.list_all(session[:user_decision])
    @count_alternatives = @lsd_decisionalternative.count
    @user_login = session[:user_login]
    @decision_name = session[:user_decisionName]
    @decision_id = session[:user_decision]
    @simon_bubble_says = "alternatives_edit"
    @jQuery = "edit_lsd_decisionalternative_#{@decision_id}"
    # @hidden_tools = LsdDecision.hidden_tools(@decision_id)
    @back_url = new_tools_lsd_decisions_path

    checklist = LsdDecision.decisionChecklistId(@decision_id)
    @help_alternatives = if checklist > 0 && LsdChecklist.has_alternative(checklist)
                           LsdAlternative.where(lsd_checklists_id: checklist, status: "1")
    end

    # setup_search_results(checklist)
  end

  def setup_search_results(checklist)
    @result_set = if checklist.to_i == 0
                    perform_google_search(session[:user_decisionName])
    else
                    perform_wiki_search(checklist)
    end
  end

  def perform_google_search(query)
    response = Faraday.get("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{URI.encode(query)}")
    JSON.parse(response.body)
  end

  def perform_wiki_search(checklist)
    pattern = LsdChecklist.wiki(checklist, session[:locale])
    return unless pattern.present? && pattern != "foo"

    locale = session[:locale].split("-").first
    response = Faraday.get("http://#{locale}.wikipedia.org/w/api.php", {
      action: "opensearch",
      search: pattern,
      format: "json"
    })

    JSON.parse(response.body)
  end
end
