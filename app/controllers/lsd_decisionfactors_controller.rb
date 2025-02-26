class LsdDecisionfactorsController < ApplicationController
  before_action :verify_user
  # before_action :set_decision, only: [ :new, :importance, :edit ]
  # before_action :set_lsd_decisionfactor, only: [ :importance, :edit ]


  protect_from_forgery except: [ :create, :update, :destroy ]

  # GET /lsd_decisionfactors
  def index
    redirect_to root_path
  end

  # GET /lsd_decisionfactors/1
  def show
    redirect_to root_path
  end

  # GET /lsd_decisionfactors/new
  # GET /lsd_decisionfactors/new.xml
  def new
    if LsdDecisionfactor.count_records(session[:user_decision]) > 0
      redirect_to lsd_decisionfactors_path("/#{session[:user_decision]}/edit")
    else
      checklist = LsdDecision.decisionChecklistId(session[:user_decision])
      @help_factors = nil
      @locale = session[:locale]

      if checklist.to_i > 0
        # Checklist categories
        @checklistcategories = LsdChecklist.factorcategories(checklist).strip.split(",")

        # Fix column name usage by ensuring proper quoting
        sanitized_locale = ActiveRecord::Base.connection.quote_column_name(@locale)

        # Retrieve checklist factors safely
        @help_factors = LsdFactorlist.returnFactorList(@locale, checklist).to_a

        @categorynamesHash = {}
        @factorsIdHash = {}
        @factorsNameHash = {}

        LsdFactorlist.factor_help_list(@categorynamesHash, @factorsIdHash, @factorsNameHash, @checklistcategories, @help_factors, @locale)

        @topFactors = LsdFactorlist.get_top10factorsbydecision(checklist, @locale)
      end

      @lsd_decisionfactor = LsdDecisionfactor.new
      @user_login = session[:user_login]
      @decisionName = session[:user_decisionName]
      @decisionId = session[:user_decision]

      @simonBubbleSays = "factors_new"
      @jQuery = "new_lsd_decisionfactor"
      @importance_selected = 0

      @hidden_tools = {}
      LsdDecision.hide_tools(@decisionId, @hidden_tools)

      # ✅ Replacing REXML with Nokogiri
      @result_set = Nokogiri::XML::Document.new

      if checklist.to_i == 0
        # When the checklist ID is zero, search Google using the decision name
        patron_google = @decisionName
      else
        # Use patterns from checklist translation for the search

        patron_google = LsdChecklist.google(checklist, session[:locale])
        patron_google = @decisionName if patron_google.to_s.blank? || patron_google.to_s == "foo"

        patron = LsdChecklist.wiki(checklist, session[:locale])
        if patron.present? && patron.to_s != "foo"
          xml_response = Net::HTTP.get_response(URI("http://#{@locale.to_s.split('-')[0]}.wikipedia.org/w/api.php?action=opensearch&search=#{CGI.escape(patron)}&format=xml"))

          # ✅ Use Nokogiri instead of REXML
          @result_set = Nokogiri::XML(xml_response.body)
        end
      end

      # Prepare the data for Turbo Stream response
      @wikititles = []
      @wikidescriptions = []
      @wikiurl = []

      respond_to do |format|
        format.html # new.html.erb
      end
    end
  end

  # GET /lsd_decisionfactors/new/importance
  # GET /lsd_decisionfactors/new/importance.xml
  def importance
    @decisionId = session[:user_decision]
    @user_login = session[:user_login]
    @decisionName = session[:user_decisionName]
    @lsd_decisionfactor = LsdDecisionfactor.find_by_lsd_decisions_id(@decisionId) # for put form
    @lsd_decisionfactorData = LsdDecisionfactor.list_all(@decisionId)

    @simonBubbleSays = "factors_importance"
    @total_factors = @lsd_decisionfactorData.size
    @jQuery = "edit_lsd_decisionfactor_#{@lsd_decisionfactor[:id]}"
    @importance_selected = 1

    @js_alert = "$('##{@jQuery}').trigger('submit');"

    # verify if life profile has data for using the life match tool
    @hidden_tools = {}
    LsdDecision.hide_tools(@decisionId, @hidden_tools)

    @factorList = @lsd_decisionfactorData.map { |factor| factor[:id].to_s }.join("|")

    respond_to do |format|
      format.html # Renders importance.html.erb
    end
  end
  # GET /lsd_decisionfactors/1/edit
  def edit
    @lsd_decisionfactor = LsdDecisionfactor.list_all(session[:user_decision])

    checklist = LsdDecision.decisionChecklistId(session[:user_decision])
    @help_factors = nil
    @locale = session[:locale]

    if checklist > 0
      # checklist categories
      @checklistcategories = LsdChecklist.factorcategories(checklist).strip.split(",")
      # checklist factors
      @help_factors = LsdFactorlist.returnFactorList(@locale, checklist)
      @categorynamesHash = {}
      @factorsIdHash = {}
      @factorsNameHash = {}

      # factors by categories
      LsdFactorlist. factor_help_list(@categorynamesHash, @factorsIdHash, @factorsNameHash, @checklistcategories, @help_factors, @locale)
      @topFactors = LsdFactorlist.get_top10factorsbydecision(checklist, @locale)
    end

    @js_alert = "validate_submit();"

    @user_login = session[:user_login]
    @decisionName = session[:user_decisionName]
    @decisionId = session[:user_decision]

    @simonBubbleSays = "factors_edit"
    @jQuery = "edit_lsd_decisionfactor_#{@decisionId}"
    @importance_selected = 0

    # verify if life profile has data for using the life match tool
    @hidden_tools = {}
    LsdDecision.hide_tools(@decisionId, @hidden_tools)

    @result_set = REXML::Document.new()

    if checklist.to_i == 0
      patron_google = @decisionName
    else
      patron_google = LsdChecklist.google(checklist, session[:locale])
      patron_google = @decisionName if patron_google.to_s == "foo" || patron_google.to_s == ""

      patron = LsdChecklist.wiki(checklist, session[:locale])
      if patron.to_s != "foo" && patron.to_s != ""
        xml_result_set = Net::HTTP.get_response(URI("http://#{@locale.to_s.split('-')[0]}.wikipedia.org/w/api.php?action=opensearch&search=#{patron.gsub(' ', '_').gsub('¿', '')}&format=xml"))
        @result_set = REXML::Document.new(xml_result_set.body)
      end
    end

    @wikititles = []
    @wikidescriptions = []
    @wikiurl = []

    respond_to do |format|
      format.html # Renders edit.html.erb
    end
  end

  # POST /lsd_decisionfactors
  # POST /lsd_decisionfactors.xml
  def create
    @user_decision = session[:user_decision]
    lsd_decisionfactor_params[:df_names].each_with_index do |(key, value), index|
      next if key.blank?
      factor = LsdDecisionfactor.create(
          lsd_decisions_id: @user_decision,
          lsd_decisionfactorlist_id: lsd_decisionfactor_params[:factor_lists][index],
        df_name: key
      )
      factor.save!
    end

    if params[:comeback] == "1"
      LsdDecision.update_comeback("'lsd_decisionfactors'", session[:user_decision])
      redirect_to lsd_decisions_path
    else
      LsdDecision.update_comeback("'lsd_decisionfactors/new/importance'", session[:user_decision])
      redirect_to new_importance_lsd_decisionfactors_path
    end
  end

  # PUT /lsd_decisionfactors/1
  # PUT /lsd_decisionfactors/1.xml
  def update
    if(params[:importance].nil?) #come from update factors form
      @actual_factors = params[:actual_factors].split "|"
      @actual_factors.delete(@actual_factors[0])

      #total of new factors
      totalfactors = params[:totalfactors].to_i
      importance = totalfactors
      temp=0
      #update the actual factor ids
      for factor in @actual_factors do
        @lsd_factor = LsdDecisionfactor.find(factor)
        if(params[:"lsd_decisionfactor_#{factor}"].strip == "" )
          @lsd_factor.destroy
          temp=1
        else
          @lsd_factor.df_name = params[:"lsd_decisionfactor_#{factor}"]
          @lsd_factor.lsd_decisionfactorlist_id = params[:"factor_list_#{factor}"]
          @lsd_factor.df_importance = importance
          @lsd_factor.save!
          importance = importance-1
        end
      end

      #create new factor
      for i in (@actual_factors.size+1)..15 do
        if(params[:"new_lsd_decisionfactor_#{i}"].strip != "" )
          @lsd_f = LsdDecisionfactor.new(params[:lsd_decisionfactor])
          @lsd_f.lsd_decisions_id = session[:user_decision]
          @lsd_f.df_name = params[:"new_lsd_decisionfactor_#{i}"]
          @lsd_f.df_importance = importance
          @lsd_f.lsd_decisionfactorlist_id = params[:"new_factor_list_#{i}"]
          @lsd_f.save
          importance = importance-1
       end
     end

     #if a factor is removed the factor's score are reseted
      if(temp==1 && session[:user_decisionNavigation][5]==1)
        #LsdDecisionscorefactor.resetFactorsScores(session[:user_decision])
        LsdDecision.updateFactorFlag(session[:user_decision],1)
        session[:factorflag]=1 #1: summary disable
        flash[:reviewscorefactors]=1  #alert for user to reviewing the score factors
      end

     if(params[:comeback].to_s == "1")
        LsdDecision.update_comeback("'lsd_decisionfactors'", session[:user_decision])
        redirect_to lsd_decisions_path
     else #come back to the next step
       LsdDecision.update_comeback("'lsd_decisionfactors/new/importance'", session[:user_decision])
       redirect_to lsd_decisionfactors_path+"/new/importance"
     end
    else #came from factor importance level page

      importance = params[:importance].to_i;
        factors = params[:factors].split "|"
        for i in 1..params[:importance].to_i do
          LsdDecisionfactor.updateimportance(factors[i-1], importance)
          importance = importance-1
        end
        if( session[:user_decisionNavigation][5]==1 )#factor scores already in use
          #LsdDecisionscorefactor.resetFactorsScores(session[:user_decision])
          LsdDecision.updateFactorFlag(session[:user_decision],1)
          session[:factorflag]=1 #1: summary disable
          flash[:reviewscorefactors]=1 #alert for user to reviewing the score factors
        end

      LsdDecision.update_comeback("'lsd_decisionfactors/new/importance'", session[:user_decision])
      if(params[:comeback].to_s == "1")
        redirect_to lsd_decisions_path
      else #come back to the next step
        if(LsdDecisionscorefactor.count_records(session[:user_decision])>0)
          @lsd_decisionscorefactor = LsdDecisionscorefactor.listAll(session[:user_decision])
          redirect_to edit_lsd_decisionscorefactor_path(@lsd_decisionscorefactor[0][:lsd_decisionalternatives_id])
        else
          redirect_to new_lsd_decisionscorefactor_path
        end
      end
    end #end importance.nil?
  end

  # DELETE /lsd_decisionfactors/1
  # DELETE /lsd_decisionfactors/1.xml
  def destroy
    # Determine if the request is from an iPhone
    if params[:disp].present? && params[:disp] == "iphone"
      @json_result = { result: [ { code: "2" } ], status: "500" }

      if params[:fact_id].present?
        @lsd_decisionfactor = LsdDecisionfactor.find(params[:fact_id])
        importance_deleted = @lsd_decisionfactor.df_importance
        @lsd_decisionfactor.destroy

        # Update importance values for all decision factors
        LsdDecisionfactor.updateimportancevalues(params[:dec_id], importance_deleted)

        # Reset the factor's scores after removal
        LsdDecision.updateFactorFlag(params[:dec_id], 1)

        @json_result = { result: [ { dec_id: params[:dec_id], sid: "#{@cod_verify_iphone}-#{params[:sid]}" } ], status: "200" }
      end
    else
      # For non-iPhone (standard web requests)
      verify_authenticity_token # Ensure CSRF protection for web requests.

      @lsd_decisionfactor = LsdDecisionfactor.find(params[:id])
      importance_deleted = @lsd_decisionfactor.df_importance
      @lsd_decisionfactor.destroy

      # Update importance values for all decision factors
      LsdDecisionfactor.updateimportancevalues(session[:user_decision], importance_deleted)

      # Reset the factor's scores after removal
      LsdDecision.updateFactorFlag(session[:user_decision], 1)
    end

    respond_to do |format|
      format.html
      # If it's not a Turbo Stream, provide a fallback response (redirect or JSON)
      format.json { render json: @json_result }
      format.html { redirect_to lsd_decisionfactors_path + "/#{session[:user_decision]}/edit" }
    end
  end

  private

  def lsd_decisionfactor_params
    params.require(:lsd_decisionfactor).permit(:comeback, :totalfactors, df_names: [], factor_lists: [])
  end

  def process_iphone_update
    if params[:importance].nil?
      update_factors_from_iphone
    else
      update_factors_from_importance_level_page
    end
  end

  def update_factors_from_iphone
    @actual_factors = params[:actual_factors].split("|").reject(&:blank?)
    total_factors = params[:totalfactors].to_i
    importance = total_factors

    @actual_factors.each do |factor|
      lsd_factor = LsdDecisionfactor.find_by(id: factor)
      next unless lsd_factor

      if params[:"lsd_decisionfactor_#{factor}"].strip.blank?
        lsd_factor.destroy
      else
        lsd_factor.update!(
          df_name: params[:"lsd_decisionfactor_#{factor}"],
          lsd_decisionfactorlist_id: params[:"factor_list_#{factor}"],
          df_importance: importance
        )
        importance -= 1
      end
    end

    create_new_factors(importance)
    LsdDecision.update_seccion_and_comeback_off("1;1;1;1;1;0;0;0;0;0;0;0;0;0;0;;", "lsd_decisionfactors/new/importance", params[:dec_id])

    render json: { result: [ { dec_id: params[:dec_id], sid: "#{@cod_verify_iphone}-#{params[:sid]}" } ], status: "200" }
  end

  def create_new_factors(importance)
    (@actual_factors.size + 1..15).each do |i|
      if params[:"new_lsd_decisionfactor_#{i}"].strip.present?
        LsdDecisionfactor.create!(
          lsd_decisions_id: params[:dec_id],
          df_name: params[:"new_lsd_decisionfactor_#{i}"],
          df_importance: importance,
          lsd_decisionfactorlist_id: params[:"new_factor_list_#{i}"]
        )
        importance -= 1
      end
    end
  end

  def update_factors_from_importance_level_page
    importance = params[:importance].to_i
    return if params[:factors] == params[:actualfactors]

    factors = params[:factors].split("|")
    factors.each_with_index do |factor, i|
      LsdDecisionfactor.updateimportance(factor, importance)
      importance -= 1
    end

    LsdDecision.update_seccion_and_comeback_off("1;1;1;1;1;0;0;0;0;0;0;0;0;0;0;;", "lsd_decisionfactors/new/importance", params[:dec_id])

    render json: { result: [ { dec_id: params[:dec_id], sid: "#{@cod_verify_iphone}-#{params[:sid]}" } ], status: "200" }
  end

  def process_update_factors
    if params[:importance].nil?
      update_factors_from_regular_form
    else
      process_importance_from_regular_form
    end
  end

  def update_factors_from_regular_form
    @actual_factors = params[:actual_factors].split("|").reject(&:blank?)
    total_factors = params[:totalfactors].to_i
    importance = total_factors
    temp = 0

    @actual_factors.each do |factor|
      lsd_factor = LsdDecisionfactor.find_by(id: factor)
      next unless lsd_factor

      if params[:"lsd_decisionfactor_#{factor}"].strip.blank?
        lsd_factor.destroy
        temp = 1
      else
        lsd_factor.update!(
          df_name: params[:"lsd_decisionfactor_#{factor}"],
          lsd_decisionfactorlist_id: params[:"factor_list_#{factor}"],
          df_importance: importance
        )
        importance -= 1
      end
    end

    create_new_factors(importance)

    if temp == 1 && session[:user_decisionNavigation][5] == 1
      LsdDecision.updateFactorFlag(session[:user_decision], 1)
      session[:factorflag] = 1
      flash[:reviewscorefactors] = 1
    end

    navigate_after_update
  end

  def process_importance_from_regular_form
    importance = params[:importance].to_i

    factors = params[:factors].split("|")
    factors.each_with_index do |factor, i|
      LsdDecisionfactor.updateimportance(factor, importance)
      importance -= 1
    end

    LsdDecision.update_comeback("'lsd_decisionfactors/new/importance'", session[:user_decision])
    navigate_after_update
  end

  def navigate_after_update
    if params[:comeback].to_s == "1"
      redirect_to lsd_decisions_path
    else
      redirect_to lsd_decisionfactors_path + "/new/importance"
    end
  end

  def verify_iphone
    nil if params[:disp].blank?

    # Placeholder for iPhone-specific logic
    # This is where you can add checks to validate or handle the iPhone case
  end
end
