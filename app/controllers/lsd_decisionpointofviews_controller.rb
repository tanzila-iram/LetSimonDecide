class LsdDecisionpointofviewsController < ApplicationController
  before_action :verify_user
  protect_from_forgery except: [ :create, :update, :destroy ]


  # Redirect all index and show actions to the home page
  def index
    redirect_to root_path
  end

  def show
    redirect_to root_path
  end

  # GET /lsd_decisionpointofviews/new
  def new
    @simonBubbleSays = "Here, consider all the information you’ve gathered so far and rely solely on logic and reason for your answer."
    @decisionId = session[:user_decision]
    if LsdDecisionpointofview.count_records(session[:user_decision]) > 0
      redirect_to edit_lsd_decisionpointofview_path(session[:user_decision])
    else
      setup_new_action
    end
  end

  # GET /lsd_decisionpointofviews/1/edit
  def edit
    @user_login = session[:user_login]
    @decisionName = session[:user_decisionName]
    @decisionId = session[:user_decision]

    @lsd_decisionpointofview = LsdDecisionpointofview.list_all(@decisionId)
    @lsd_alternatives = LsdDecisionalternative.list_all(@decisionId)

    #for checkboxes
    @matchPoints = Hash.new
    for match in @lsd_decisionpointofview do
      @matchPoints[match.lsd_decisionalternatives_id]  = match.dpv_match
    end

    @simonBubbleSays = "Here, consider all the information you’ve gathered so far and rely solely on logic and reason for your answer."
    @jQuery = "edit_lsd_decisionpointofview_"+@decisionId.to_s

    #verify if life profile has data for using the life match tool
    @hidden_tools = Hash.new
    LsdDecision.hide_tools(@decisionId, @hidden_tools)

    @back = new_lsd_decisionalternative_path
    if(@hidden_tools["hide_scores"]==0)
      @back = new_lsd_decisionscorefactor_path
    end
    if(@hidden_tools["hide_lifematch"]==0)
      @back = edit_lsd_decisionmatchactivity_path(@decisionId)
    end

  end

  # POST /lsd_decisionpointofviews
  def create
    @temp = params[:alternatives].split(":")
    i = 1
    params[:lsd_decisionpointofview][:lsd_decisions_id] = session[:user_decision]
    for alternative in @temp do
      params[:lsd_decisionpointofview][:lsd_decisionalternatives_id] = alternative
      params[:lsd_decisionpointofview][:dpv_total] = (params[:lsd_decisionpointofview][alternative].nil?) ? 0 : (params[:lsd_decisionpointofview][alternative].size) * 5
      params[:lsd_decisionpointofview][:dpv_match] = (params[:lsd_decisionpointofview][alternative].nil?) ? "" : params[:lsd_decisionpointofview][alternative].join(":")
      # @lsd_decisionpointofview = LsdDecisionpointofview.find_or_create_by(lsd_decisionpointofview_params)
       # Define lookup keys
      lookup_keys = {
        lsd_decisions_id: lsd_decisionpointofview_params[:lsd_decisions_id],
        lsd_decisionalternatives_id: lsd_decisionpointofview_params[:lsd_decisionalternatives_id]
      }

      # Find existing record or initialize a new one
      @lsd_decisionpointofview  = LsdDecisionpointofview.find_or_initialize_by(lookup_keys)

        # Update attributes (whether it's a new record or existing)
      @lsd_decisionpointofview .assign_attributes(lsd_decisionpointofview_params)

      if( !@lsd_decisionpointofview.save )
        i = 0
      end
    end

    respond_to do |format|
      if (i == 1 )
        if(session[:user_decisionNewTools][2]==1)
           session[:user_decisionNewTools][2]=0
           LsdDecision.updateDecisionNewTools(session[:user_decisionNewTools], session[:user_decision])
        end
        session[:user_decisionNavigation][10]=1
        LsdDecision.updateSectionCreated(session[:user_decisionNavigation], session[:user_decision])

        if(params[:comeback].to_s == "1")
          LsdDecision.update_comeback("'lsd_decisionpointofviews'", session[:user_decision])
          format.html { redirect_to lsd_decisions_path }
        else
          #The factor score is not completed and it is blocked
          if(session[:factorflag]==1)
            format.html { redirect_to new_lsd_decisionscorefactor_path }
          else
            format.html { redirect_to lsd_decisions_path + "/show/simonsays" }
          end
        end #end if save and comeback
      else
        format.html { redirect_to lsd_decisionpointofviews_path+"/new" }
      end
    end
  end

  # PUT /lsd_decisionpointofviews/1
  def update
    alternatives = params[:alternatives].split(":")

    alternatives.each do |alternative|
      total, match = calculate_total_and_match(alternative)
      LsdDecisionpointofview.updatePointofviewMatch(match, total, alternative)

      if LsdDecisionpointofview.existrecord(session[:user_decision], alternative).zero?
        point_of_view_params = prepare_point_of_view_params(alternative, total, match)
        LsdDecisionpointofview.create(point_of_view_params)
      end
    end

    handle_update_response
  end

  # DELETE /lsd_decisionpointofviews/1
  def destroy
    @lsd_decisionpointofview = LsdDecisionpointofview.find(params[:id])
    @lsd_decisionpointofview.destroy

    respond_to do |format|
      format.html { redirect_to lsd_decisionpointofviews_url, notice: "Decision point of view was successfully deleted." }
    end
  end

  private

  def lsd_decisionpointofview_params
    params.require(:lsd_decisionpointofview).permit(:dpv_match, :dpv_total, :lsd_decisions_id, :lsd_decisionalternatives_id, alternative_ids: [])
  end

  def setup_new_action
    @user_login = session[:user_login]
    @decision_name = session[:user_decisionName]
    @decision_id = session[:user_decision]

    @lsd_decisionpointofview = LsdDecisionpointofview.new
    @lsd_alternatives = LsdDecisionalternative.list_all(@decision_id)

    @simon_bubble_says = "matchpointofview_1"
    @jquery = "new_lsd_decisionpointofview"

    setup_hidden_tools_and_back_path(@decision_id)

    respond_to do |format|
      format.html # new.html.erb
    end
  end

  def setup_hidden_tools_and_back_path(decision_id)
    @hidden_tools = {}
    LsdDecision.hide_tools(decision_id, @hidden_tools)

    @back = if @hidden_tools["hide_scores"].zero?
              new_lsd_decisionscorefactor_path
    elsif @hidden_tools["hide_lifematch"].zero?
              edit_lsd_decisionmatchactivity_path(decision_id)
    else
              new_lsd_decisionalternative_path
    end
  end

  def prepare_point_of_view_params(alternative, total = nil, match = nil)
    dpv_total, dpv_match = calculate_total_and_match(alternative)

    { 
      lsd_decisions_id: session[:user_decision],
      lsd_decisionalternatives_id: alternative,
      dpv_total: dpv_total,
      dpv_match: dpv_match
    }

  end

  def calculate_total_and_match(alternative)
    total = params[alternative]&.size.to_i * 5
    match = params[alternative]&.join(":") || ""
    [ total, match ]
  end

  def handle_create_response(all_saved)
    respond_to do |format|
      if all_saved
        post_create_updates
        format.html { redirect_after_create }
      else
        format.html { redirect_to new_lsd_decisionpointofview_path, alert: "Error creating decision point of view." }
      end
    end
  end

  def post_create_updates
    if session[:user_decisionNewTools][2] == 1
      session[:user_decisionNewTools][2] = 0
      LsdDecision.update_decision_new_tools(session[:user_decisionNewTools], session[:user_decision])
    end

    session[:user_decisionNavigation][10] = 1
    LsdDecision.updateSectionCreated(session[:user_decisionNavigation], session[:user_decision])
  end

  def redirect_after_create
    if params[:comeback].to_s == "1"
      LsdDecision.update_comeback("'lsd_decisionpointofviews'", session[:user_decision])
      redirect_to lsd_decisions_path
    else
      session[:factorflag] == 1 ? redirect_to(new_lsd_decisionscorefactor_path) : redirect_to("#{lsd_decisions_path}/show/simonsays")
    end
  end

  def handle_update_response
    if params[:comeback].to_s == "1"
      LsdDecision.update_comeback("'lsd_decisionpointofviews'", session[:user_decision])
      redirect_to lsd_decisions_path
    else
      redirect_to(session[:factorflag] == 1 ? new_lsd_decisionscorefactor_path : "#{lsd_decisions_path}/show/simonsays")
    end
  end

end
