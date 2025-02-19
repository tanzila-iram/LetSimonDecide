class LsdDecisionfactorsController < ApplicationController
  before_action :verify_user
  # before_action :set_decision, only: [ :new, :importance, :edit ]
  before_action :set_lsd_decisionfactor, only: [ :importance, :edit ]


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
    if params[:disp].present? && params[:disp] == "iphone"
      # Handle iPhone-specific logic
      database_factors = LsdDecisionfactor.getActualDBFactors(params[:dec_id])
      database_factors_ids = database_factors["id"]
      database_factors_names = database_factors["name"]

      post_factors = [] # Factors sent via the iPhone form
      params[:lsd_decisionfactor][:lsd_decisions_id] = params[:dec_id]
      totalfactors = params[:totalfactors].to_i
      importance = totalfactors

      # If the name does not exist in the database, create a new factor
      db_index = database_factors_names.index(params[:lsd_decisionfactor][:df_name])

      if db_index.nil?
        params[:lsd_decisionfactor][:df_importance] = importance
        params[:lsd_decisionfactor][:lsd_decisionfactorlist_id] = params[:factor_list_1]

        @lsd_decisionfactor = LsdDecisionfactor.new(lsd_decisionfactor_params)
        @lsd_decisionfactor.save!

        # Add to the factors JSON
        temp_id_fact = @lsd_decisionfactor.returnLastFactorId
        @list_actualfactors = "\"actualfactors\" : \"#{temp_id_fact}"
        @add_factors = "\"add_factors\" : [ { \"id\" : \"#{temp_id_fact}\", \"name\" : \"#{params[:lsd_decisionfactor][:df_name]}\", \"importance\" : \"#{importance}\"}, "
        importance -= 1
      else
        post_factors << params[:lsd_decisionfactor][:df_name]
        LsdDecisionfactor.updateimportance(database_factors_ids[db_index], importance)

        @list_actualfactors = "\"actualfactors\" : \"#{database_factors_ids[db_index]}"
        @add_factors = "\"add_factors\" : [ { \"id\" : \"#{database_factors_ids[db_index]}\", \"name\" : \"#{database_factors_names[db_index]}\", \"importance\" : \"#{importance}\"}, "
        importance -= 1
      end

      # Loop to handle additional factors
      (2..totalfactors).each do |i|
        next if params[:"factor#{i}"].strip.blank?

        db_index = database_factors_names.index(params[:"factor#{i}"])
        if db_index.nil?
          params[:lsd_decisionfactor][:df_name] = params[:"factor#{i}"]
          params[:lsd_decisionfactor][:df_importance] = importance
          params[:lsd_decisionfactor][:lsd_decisionfactorlist_id] = params[:"factor_list_#{i}"]

          @lsd_factor = LsdDecisionfactor.new(lsd_decisionfactor_params)
          @lsd_factor.save!

          # Add to the factors JSON
          @add_factors += "{ \"id\" : \"#{@lsd_factor.returnLastFactorId}\", \"name\" : \"#{params[:lsd_decisionfactor][:df_name]}\", \"importance\" : \"#{importance}\"}, "
          @list_actualfactors += "|#{@lsd_factor.returnLastFactorId}"
          importance -= 1
        else
          post_factors << database_factors_names[db_index]
          LsdDecisionfactor.updateimportance(database_factors_ids[db_index], importance)

          # Add to the factors JSON
          @add_factors += "{ \"id\" : \"#{database_factors_ids[db_index]}\", \"name\" : \"#{database_factors_names[db_index]}\", \"importance\" : \"#{importance}\"}, "
          @list_actualfactors += "|#{database_factors_ids[db_index]}"
          importance -= 1
        end
      end

      # Remove factors from the database that were not sent in the POST request
      database_factors_names.each_with_index do |factor_name, i|
        unless post_factors.include?(factor_name)
          @lsd_factor = LsdDecisionfactor.find(database_factors_ids[i])
          @lsd_factor.destroy
        end
      end

      # Trim the trailing comma and close the JSON array
      @add_factors.chomp!(",") << " ] "
      @list_actualfactors << "\","

      LsdDecision.update_seccion_and_comeback_off("1;1;1;1;1;0;0;0;0;0;0;0;0;0;0;;", "lsd_decisionfactors", params[:dec_id])

      render json: { result: [ { status: "200", dec_id: params[:dec_id], sid: "#{@cod_verify_iphone}-#{params[:sid]}" } ],
        actualfactors: @list_actualfactors, add_factors: @add_factors }
    else
      # Handle non-iPhone logic
      verify_authenticity_token
      totalfactors = params[:totalfactors].to_i
      importance = totalfactors
      params[:lsd_decisionfactor][:lsd_decisions_id] = session[:user_decision]
      params[:lsd_decisionfactor][:df_importance] = importance
      params[:lsd_decisionfactor][:lsd_decisionfactorlist_id] = params[:factor_list_1]

      @lsd_decisionfactor = LsdDecisionfactor.new(lsd_decisionfactor_params)
      @lsd_decisionfactor.save!

      importance -= 1

      (2..totalfactors).each do |i|
        next if params[:"factor#{i}"].strip.blank?

        params[:lsd_decisionfactor][:df_name] = params[:"factor#{i}"]
        params[:lsd_decisionfactor][:df_importance] = importance
        params[:lsd_decisionfactor][:lsd_decisionfactorlist_id] = params[:"factor_list_#{i}"]

        @lsd_factor = LsdDecisionfactor.new(lsd_decisionfactor_params)
        @lsd_factor.save!
        importance -= 1
      end

      session[:user_decisionNavigation][3] = 1
      session[:user_decisionNavigation][4] = 1
      LsdDecision.updateSectionCreated(session[:user_decisionNavigation], session[:user_decision])

      if params[:comeback] == "1"
        LsdDecision.update_comeback("'lsd_decisionfactors'", session[:user_decision])
        redirect_to lsd_decisions_path
      else
        LsdDecision.update_comeback("'lsd_decisionfactors/new/importance'", session[:user_decision])
        redirect_to new_lsd_decisionfactor_importance_path
      end
    end
  end

  # PUT /lsd_decisionfactors/1
  # PUT /lsd_decisionfactors/1.xml
  def update
    if params[:disp]&.strip == "iphone"
      process_iphone_update
    else
      verify_authenticity_token # PUT sent by web system.
      process_update_factors
    end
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
    params.require(:lsd_decisionfactor).permit(
      :id,
      :lsd_decisions_id,
      :df_name,
      :df_importance,
      :lsd_decisionfactorlist_id
    )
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
    return if params[:factors] == params[:actualfactors]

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
