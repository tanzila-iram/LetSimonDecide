class LsdDecisionpointofviewsController < ApplicationController
  before_action :verify_user

  # Redirect all index and show actions to the home page
  def index
    redirect_to root_path
  end

  def show
    redirect_to root_path
  end

  # GET /lsd_decisionpointofviews/new
  def new
    if LsdDecisionpointofview.count_records(session[:user_decision]) > 0
      redirect_to edit_lsd_decisionpointofview_path(session[:user_decision])
    else
      setup_new_action
    end
  end

  # GET /lsd_decisionpointofviews/1/edit
  def edit
    @user_login = session[:user_login]
    @decision_name = session[:user_decisionName]
    @decision_id = session[:user_decision]

    @lsd_decisionpointofview = LsdDecisionpointofview.list_all(@decision_id)
    @lsd_alternatives = LsdDecisionalternative.list_all(@decision_id)

    @match_points = @lsd_decisionpointofview.each_with_object({}) do |match, hash|
      hash[match.lsd_decisionalternatives_id] = match.dpv_match
    end

    @simon_bubble_says = "matchpointofview_1"
    @jquery = "edit_lsd_decisionpointofview_#{@decision_id}"

    setup_hidden_tools_and_back_path(@decision_id)
  end

  # POST /lsd_decisionpointofviews
  def create
    alternatives = params[:alternatives].split(":")
    all_saved = true

    alternatives.each do |alternative|
      point_of_view_params = prepare_point_of_view_params(alternative)
      @lsd_decisionpointofview = LsdDecisionpointofview.new(point_of_view_params)
      all_saved &&= @lsd_decisionpointofview.save
    end
    handle_create_response(all_saved)
  end

  # PUT /lsd_decisionpointofviews/1
  def update
    alternatives = params[:alternatives].split(":")

    alternatives.each do |alternative|
      total, match = calculate_total_and_match(alternative)
      LsdDecisionpointofview.update_pointofview_match(match, total, alternative)

      if LsdDecisionpointofview.exist_record(session[:user_decision], alternative).zero?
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

  # Strong params for `update` and `create`
  def lsd_decisionpointofview_params
    params.require(:lsd_decisionpointofview).permit(:dpv_match, :dpv_total, :lsd_decisions_id, :lsd_decisionalternatives_id)
  end
end
