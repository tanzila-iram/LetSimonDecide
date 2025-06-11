require 'rexml/document'

class LsdDecisionscorefactorsController < ApplicationController
  before_action :verify_user
  protect_from_forgery except: [ :create, :update ]

  # GET /lsd_decisionscorefactors/new
  def new
    @lsd_decisionalternative = LsdDecisionalternative.list_all(session[:user_decision])
    @temp_countScoreFactors = LsdDecisionscorefactor.count_records(session[:user_decision])
    if(@temp_countScoreFactors== @lsd_decisionalternative.size) #all alternative was matched
      @lsd_decisionscorefactor = LsdDecisionscorefactor.list_all(session[:user_decision])
      redirect_to lsd_decisionscorefactors_path+"/"+@lsd_decisionscorefactor[0][:lsd_decisionalternatives_id].to_s+"/edit"
    else
      @user_login = session[:user_login]        
      @decision_name = session[:user_decisionName]
      @decisionId = session[:user_decision]
      
      @lsd_decisionscorefactor = LsdDecisionscorefactor.new
      @lsd_decisionfactor = LsdDecisionfactor.list_all(@decisionId)
      
      @count = LsdDecisionscorefactor.count_records(@decisionId)
      @actualAlternative = @lsd_decisionalternative[@count][:id]
      @actualAlternative_name = @lsd_decisionalternative[@count][:da_name]
      
      @back_url = @count==0 ? lsd_decisionfactors_path+"/new/importance" :  edit_lsd_decisionscorefactor_path(@lsd_decisionalternative[@count-1][:id])

      @simonBubbleSays = I18n.t("section.SimonBubble.scorefactors")

      @jQuery = "new_lsd_decisionscorefactor"
      
      #verify if life profile has data for using the life match tool
      @hidden_tools = Hash.new
      LsdDecision.hide_tools(@decisionId, @hidden_tools)    
      
      #for show the tips related to the decision
      checklistId = LsdDecision.decisionChecklistId(@decisionId)
      @checklistTips = checklistId>0 ? LsdScorefactortip.getAllCheckListTips(checklistId, session[:locale]) : nil
      
      @result_set = REXML::Document.new()

      #jucachap (edited by)
      if checklistId.to_i == 0 #cuando el id del checklist es cero se hace la busqueda solo por google con el nombre de la decision
        uri = URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{@decisionName.gsub(' ','%20')}") rescue nil
        #uri = nil
        if !uri.nil?
          @gsearch = Net::HTTP.get(URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{@decisionName.gsub(' ','%20').gsub('¿','')}")) #&callback=foo&context=bar
          begin
            # Check if @gsearch is a valid JSON object
            valid_json = JSON.parse(@gsearch)
            decoded = ActiveSupport::JSON.decode(@gsearch)
            @gsearchYAML = decoded.presence || { 'responseData' => { 'results' => [] } }
          rescue JSON::ParserError, TypeError
            # Send the empty response
            @gsearchYAML = { 'responseData' => { 'results' => [] } }
          end
        end
      else # se hace la busqueda usando los patrones establecidos en checklisttranslation (patterns)
        patron_google = LsdChecklist.google(checklistId, session[:locale])
        patron_google = @decisionName if (patron_google.to_s == "foo" || patron_google.to_s == "")
        # uri = URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{patron_google.to_s.gsub(' ','%20')}") rescue nil
        # #uri = nil
        # if !uri.nil? #LsdDecisionscorefactor.validateURI("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{@decisionName.gsub(' ','%20')}")
        #   @gsearch = Net::HTTP.get(URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{patron_google.to_s.gsub(' ','%20').gsub('¿','')}")) #&callback=foo&context=bar
        #   @gsearchYAML = ActiveSupport::JSON.decode( @gsearch )
        # end
      end
      #end.jucachap
      templocale=session[:locale]
      uri = URI.parse("http://#{templocale.to_s.split("-")[0]}.wikipedia.org/w/api.php?action=opensearch&search=#{@actualAlternative_name.split("(")[0].gsub(' ','_')}&format=xml") rescue nil
      #uri = nil
      if !uri.nil? #LsdDecisionscorefactor.validateURI("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{@decisionName.gsub(' ','%20')}")
        templocale = session[:locale]
        xml_result_set = Net::HTTP.get_response(URI("http://#{templocale.to_s.split("-")[0]}.wikipedia.org/w/api.php?action=opensearch&search=#{@actualAlternative_name.split("(")[0].gsub(' ','_').gsub('¿','')}&format=xml"))
        @result_set = REXML::Document.new(xml_result_set.body)
      end
    
      @wikititles = Array.new
      @wikidescriptions = Array.new
      @wikiurl = Array.new

      respond_to do |format|
        format.html # new.html.erb
      end
    end    
  end

  # GET /lsd_decisionscorefactors/1
  def show
    redirect_to "/"
  end

  # GET /lsd_decisionscorefactors/1/edit
  def edit
    @user_login = session[:user_login]        
    @decision_name = session[:user_decisionName]  
    @decisionId = session[:user_decision]
    
    @lsd_alternatives = LsdDecisionalternative.list_all(@decisionId)
    @lsd_decisionfactor = LsdDecisionfactor.list_all(@decisionId)
    
    @actualAlternative = params[:id] 
    @actualAlternative_name = LsdDecisionalternative.find(@actualAlternative).da_name
    
    @count = 0
    
    #do an alternatives id list
    @back_url = lsd_decisionfactors_path+"/new/importance"
    @alternatives = @lsd_alternatives[0][:id].to_s
    for i in 1 .. @lsd_alternatives.size-1 do
        @alternatives = @alternatives + "|" + @lsd_alternatives[i][:id].to_s
        params[:"#{i}"] = @lsd_alternatives[i][:id].to_s + "--" + @actualAlternative.to_s
        if(@lsd_alternatives[i][:id].to_s == @actualAlternative.to_s)
          @count = i
          @back_url = edit_lsd_decisionscorefactor_path(@lsd_alternatives[i-1][:id])
        end        
    end
    
    #split factors scores
    @matchFactors_list = LsdDecisionscorefactor.getMatch(@actualAlternative, @decisionId)
    @matchFactors = @matchFactors_list.split(";") #factorid:score ; factorid:score ...    
    @factorscores = Hash.new
    for i in 0 .. @matchFactors.size-1 do
      @temp = @matchFactors[i].split(":")  #factor_id : score
      @factorscores[@temp[0]] = @temp[1]
    end
    
    #get the initial text for phrase
    case @factorscores["#{@lsd_decisionfactor[0].id}"]
      when "1" then @scoretxt = "worst"
      when "2" then @scoretxt = "poor"
      when "3" then @scoretxt = "fair"
      when "4" then @scoretxt = "great"
      when "5" then @scoretxt = "best"  
    end    

    @simonBubbleSays = I18n.t("section.SimonBubble.scorefactors")
    @jQuery = "edit_lsd_decisionscorefactor_"+@actualAlternative.to_s
    
    #get selected tools
    @hidden_tools = Hash.new
    LsdDecision.hide_tools(@decisionId, @hidden_tools)    
    
    #for show the tips related to the decision
    checklistId = LsdDecision.decisionChecklistId(@decisionId)
    @checklistTips = checklistId>0 ? LsdScorefactortip.getAllCheckListTips(checklistId, session[:locale]) : nil
    
    @result_set = REXML::Document.new()

    #jucachap (edited by)
    if checklistId.to_i == 0 #cuando el id del checklist es cero se hace la busqueda solo por google con el nombre de la decision
    # uri = URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{@decisionName.gsub(' ','%20')}") rescue nil
    # #uri = nil
    #   if !uri.nil?
    #     @gsearch = Net::HTTP.get(URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{@decisionName.gsub(' ','%20').gsub('¿','')}")) #&callback=foo&context=bar
    #     @gsearchYAML = ActiveSupport::JSON.decode( @gsearch )
    #   end
    else # se hace la busqueda usando los patrones establecidos en checklisttranslation (patterns)
      patron_google = LsdChecklist.google(checklistId, session[:locale])
      patron_google = @decisionName if (patron_google.to_s == "foo" || patron_google.to_s == "")
      # uri = URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{patron_google.to_s.gsub(' ','%20')}") rescue nil
      # #uri = nil
      # if !uri.nil? #LsdDecisionscorefactor.validateURI("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{@decisionName.gsub(' ','%20')}")
      #   @gsearch = Net::HTTP.get(URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{patron_google.to_s.gsub(' ','%20').gsub('¿','')}")) #&callback=foo&context=bar
      #   @gsearchYAML = ActiveSupport::JSON.decode( @gsearch )
      # end
    end
    #end.jucachap
    templocale=session[:locale]
    uri = URI.parse("http://#{templocale.to_s.split("-")[0]}.wikipedia.org/w/api.php?action=opensearch&search=#{@actualAlternative_name.split("(")[0].gsub(' ','_')}&format=xml") rescue nil
    #uri = nil
    if !uri.nil? #LsdDecisionscorefactor.validateURI("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{@decisionName.gsub(' ','%20')}")
      templocale = session[:locale]
      xml_result_set = Net::HTTP.get_response(URI("http://#{templocale.to_s.split("-")[0]}.wikipedia.org/w/api.php?action=opensearch&search=#{@actualAlternative_name.split("(")[0].gsub(' ','_').gsub('¿','')}&format=xml"))
      @result_set = REXML::Document.new(xml_result_set.body)
    end
      
    @wikititles    = Array.new
    @wikidescriptions = Array.new
    @wikiurl = Array.new
    
  end

  # POST /lsd_decisionscorefactors
  def create
    # Set the decision ID
    decision_id = params[:disp].present? && params[:disp] == "iphone" ? params[:dec_id] : session[:user_decision]

    @lsd_decisionfactor = LsdDecisionfactor.list_all(decision_id)

    # # Build factors and total
    # dsf_factorscores, dsf_total = build_factorscore_data(@lsd_decisionfactor)

    factor_scores = []
    total_score = 0

    @lsd_decisionfactor.each do |factor|
      factor_value = params["factor_#{factor.id}"].to_i
      factor_scores << "#{factor.id}:#{factor_value}"
      total_score += (factor.df_importance * factor_value)
    end

    decision_scorefactor_params = lsd_decisionscorefactor_params.merge(
      lsd_decisions_id: decision_id,
      dsf_factorscores: factor_scores.join(";"),
      dsf_total: total_score
    )
    # Define lookup keys
    lookup_keys = {
      lsd_decisions_id: decision_scorefactor_params[:lsd_decisions_id],
      lsd_decisionalternatives_id: decision_scorefactor_params[:lsd_decisionalternatives_id]
    }

    # Find existing record or initialize a new one
    @lsd_decisionscorefactor = LsdDecisionscorefactor.find_or_initialize_by(lookup_keys)

    # Update attributes (whether it's a new record or existing)
    @lsd_decisionscorefactor.assign_attributes(decision_scorefactor_params)

    # @lsd_decisionscorefactor = LsdDecisionscorefactor.find_or_create_by(decision_scorefactor_params) 
    # Handle iphone-specific logic
    if params[:disp].present? && params[:disp] == "iphone"
      handle_iphone_create(dsf_factorscores, dsf_total)
    else
      handle_web_create
    end
  end

  # PUT /lsd_decisionscorefactors/1
  def update
    
    # Initialize variables
    dsf_factorscores = []
    dsf_total = 0
  
    # Extract factor IDs from the factors parameter
    factor_ids = params[:factors].split("|").reject(&:empty?)
  
    # Build factorscores string and calculate total
    factor_ids.each do |factor_id|
      score = params["score_#{factor_id}"].to_i
      importance = params["importance_#{factor_id}"].to_i
      
      dsf_factorscores << "#{factor_id}:#{score}"
      dsf_total += (score * importance)
    end
  
    # Join factorscores with semicolons
    dsf_factorscores = dsf_factorscores.join(";")
  
    # Find and update the record
    @lsd_decisionscorefactor = LsdDecisionscorefactor.find_by(
      lsd_decisions_id: session[:user_decision],
      lsd_decisionalternatives_id: params[:id]
    )
  
    if @lsd_decisionscorefactor.update(
      dsf_factorscores: dsf_factorscores,
      dsf_total: dsf_total
    )
      if params[:disp].present? && params[:disp] == "iphone"
        handle_iphone_update(dsf_factorscores, dsf_total)
      else
        handle_web_update(dsf_factorscores, dsf_total)
      end

    else
      # Handle failure
      render :edit
    end
  end

  # DELETE /lsd_decisionscorefactors/1
  def destroy
    @lsd_decisionscorefactor = LsdDecisionscorefactor.find(params[:id])
    @lsd_decisionscorefactor.destroy

    respond_to do |format|
      format.html { redirect_to lsd_decisionscorefactors_url }
    end
  end

 private

  # Use strong parameters for mass assignment security
  def lsd_decisionscorefactor_params
    params.require(:lsd_decisionscorefactor).permit(:lsd_decisionalternative_id).tap do |whitelisted|
      whitelisted[:lsd_decisionalternatives_id] = whitelisted.delete(:lsd_decisionalternative_id) if whitelisted[:lsd_decisionalternative_id]
    end
  end

  def build_factorscore_data_from_update(factors_array)
    dsf_factorscores = ""
    dsf_total = 0

    factors_array.each_with_index do |factor_id, index|
      next if index == 0
      temp = params[:"#{factor_id}"]
      dsf_factorscores += "#{factor_id}:#{temp};"
      dsf_total += params[:"importance_#{factor_id}"].to_i * temp.to_i
    end

    dsf_factorscores.chomp!(";")
    [ dsf_factorscores, dsf_total ]
  end

  def handle_iphone_update(dsf_factorscores, dsf_total)
    respond_to do |format|
      if LsdDecisionscorefactor.updateFactorsScores(dsf_total, dsf_factorscores, params[:alt_id])
        LsdDecision.update_comeback("'lsd_decisionscorefactors'", params[:dec_id])
        format.json { render json: { result: [ { dec_id: params[:dec_id], sid: "#{@cod_verify_iphone}-#{params[:sid]}" } ], status: "200" } }
      else
        format.json { render json: { result: [ { status: "500" } ] } }
      end
    end
  end

  def handle_web_update(dsf_factorscores, dsf_total)
    @alternativesArray = params[:alternatives].split("|")

    respond_to do |format|
      if LsdDecisionscorefactor.updateFactorsScores(dsf_total, dsf_factorscores, params[:id])
        LsdDecision.update_comeback("'lsd_decisionscorefactors'", session[:user_decision])

        if params[:comeback].to_s == "1"
          format.html { redirect_to lsd_decisions_path }
        else
          handle_redirect_on_web_update(format)
        end
      else
        format.html { render :edit }
      end
    end
  end

  def handle_redirect_on_web_update(format)
    @alternative_index = @alternativesArray.index(params[:id])
    if @alternativesArray.size - 1 == @alternative_index
      #The user update the score factor. thus he can navegate for all links availables - 01-28-2009
      if(session[:factorflag]==1)
        session[:factorflag]=0 #0:enable the summary
        LsdDecision.updateFactorFlag(session[:user_decision], 0)
      end

      handle_tools_and_redirect(format)

    else
      #check if scorefactors has all alternatives matched 
      if(LsdDecisionscorefactor.count_records(session[:user_decision]) < @alternativesArray.size)
        format.html { redirect_to new_lsd_decisionscorefactor_path  }
      else
        format.html { redirect_to lsd_decisionscorefactors_path+"/"+@alternativesArray[@alternative_index+1].to_s+"/edit"  }
      end  
    end
  end

  def build_factorscore_data(lsd_decisionfactor)
    dsf_factorscores = ""
    dsf_total = 0

    lsd_decisionfactor.each do |factor|
      temp = params[:"#{factor[:id]}"]
      dsf_factorscores += "#{factor[:id]}:#{temp};"
      dsf_total += factor.df_importance * temp.to_i
    end

    # Remove last semicolon
    dsf_factorscores.chomp!(";")

    [ dsf_factorscores, dsf_total ]
  end

  def handle_iphone_create(dsf_factorscores, dsf_total)
    # Check if the score exists
    if LsdDecisionscorefactor.getMatch(params[:lsd_decisionscorefactor][:lsd_decisionalternatives_id], params[:lsd_decisionscorefactor][:lsd_decisions_id]) == 0
      @lsd_decisionscorefactor = LsdDecisionscorefactor.new(params[:lsd_decisionscorefactor])
      error = @lsd_decisionscorefactor.save ? 0 : 1
    else
      LsdDecisionscorefactor.updateFactorsScores(dsf_total, dsf_factorscores, params[:lsd_decisionscorefactor][:lsd_decisionalternatives_id])
      error = 0
    end

    respond_to do |format|
      if error == 0
        update_come_back_and_tools(params[:dec_id])
        format.json { render json: { result: [ { dec_id: params[:dec_id], sid: "#{@cod_verify_iphone}-#{params[:sid]}" } ], status: "200" } }
      else
        format.json { render json: { result: [ { status: "500" } ] } }
      end
    end
  end

  def handle_web_create

    respond_to do |format|
      if @lsd_decisionscorefactor.save
        session[:user_decisionNavigation][5] = 1
        LsdDecision.updateSectionCreated(session[:user_decisionNavigation], session[:user_decision])

        if params[:comeback].to_s == "1"
          LsdDecision.update_comeback("'lsd_decisionscorefactors'", session[:user_decision])
          format.html { redirect_to lsd_decisions_path }
        else
          handle_redirect_on_web_create(format)
        end
      else
        format.html { render :new }
      end
    end
  end

  def handle_redirect_on_web_create(format)
    if LsdDecisionscorefactor.count_records(session[:user_decision]) == LsdDecisionalternative.count_records(session[:user_decision])
      handle_tools_and_redirect(format)
    else
      format.html { redirect_to new_lsd_decisionscorefactor_path }
    end
  end

  def handle_tools_and_redirect(format)
    if session[:user_decisionNewTools][0] == 1
      session[:user_decisionNewTools][0] = 0
      LsdDecision.updateDecisionNewTools(session[:user_decisionNewTools], session[:user_decision])
    end

    @hidden_tools = Hash.new
    LsdDecision.hide_tools(session[:user_decision], @hidden_tools)
    if @hidden_tools["hide_lifematch"] == 0
      redirect_to_lifematch_or_pointofview(format)
    else
      redirect_to_pointofview_or_complete(format)
    end
  end

  def redirect_to_lifematch_or_pointofview(format)
    if LsdDecisionmatchgoal.count_records(session[:user_decision]) > 0
      @matchgoals = LsdDecisionmatchgoal.list_all(session[:user_decision])
      format.html { redirect_to edit_lsd_decisionmatchgoal_path(@matchgoals[0][:lsd_goals_id].to_s) }
    else
      format.html { redirect_to new_lsd_decisionmatchgoal_path }
    end
  end

  def redirect_to_pointofview_or_complete(format)
    if @hidden_tools["hide_pointofview"] == 0
      redirect_to_pointofview_or_complete_page(format)
    else
      format.html { redirect_to  show_simonsays_lsd_decisions_path }
    end
  end

  def redirect_to_pointofview_or_complete_page(format)
    if LsdDecisionpointofview.count_records(session[:user_decision]) > 0
      format.html { redirect_to edit_lsd_decisionpointofview_path(session[:user_decision]) }
    else
      format.html { redirect_to new_lsd_decisionpointofview_path }
    end
  end

  def update_come_back_and_tools(dec_id)
    if LsdDecisionscorefactor.count_records(dec_id) == LsdDecisionalternative.count_records(dec_id)
      LsdDecision.update_comeback("'lsd_decisionscorefactors'", dec_id)
    end
    LsdDecision.updateSectionCreated([ 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, nil, nil ], dec_id)
  end

  # Google search helper
  def search_google(decision_name, checklist_id)
    if checklist_id.to_i == 0
      uri = URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{decision_name.gsub(' ', '%20')}")
      return if uri.nil?

      @gsearch = Net::HTTP.get(uri)
      begin
        valid_json = JSON.parse(@gsearch)
        decoded = ActiveSupport::JSON.decode(@gsearch)
        @gsearchYAML = decoded.presence || { "responseData" => { "results" => [] } }
      rescue JSON::ParserError, TypeError
        @gsearchYAML = { "responseData" => { "results" => [] } }
      end
    end
  end

  # Factor scores parsing helper
  def parse_factorscores(match_factors)
    factors = {}
    match_factors.each do |factor|
      factor_id, score = factor.split(":")
      factors[factor_id] = score
    end
    factors
  end

  # Set the score text based on the factor score
  def factor_score_text(score)
    case score
    when "1" then "worst"
    when "2" then "poor"
    when "3" then "fair"
    when "4" then "great"
    when "5" then "best"
    end
  end

  # Set the back URL for edit page
  def set_back_url_for_edit(actual_alternative)
    @lsd_alternatives.each_with_index do |alternative, index|
      if alternative[:id].to_s == actual_alternative.to_s
        @back_url = edit_lsd_decisionscorefactor_path(@lsd_alternatives[index - 1][:id]) if index > 0
      end
    end
  end
end
