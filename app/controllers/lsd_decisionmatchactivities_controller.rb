class LsdDecisionmatchactivitiesController < ApplicationController
  before_action :verify_user
  before_action :set_decision_data, only: [ :new, :edit, :create, :update ]

  # GET /lsd_decisionmatchactivities
  def index
    redirect_to root_path
  end

  # GET /lsd_decisionmatchactivities/1
  def show
    redirect_to root_path
  end

  # GET /lsd_decisionmatchactivities/new
  def new
    @lsd_alternatives = LsdDecisionalternative.list_all(session[:user_decision])
    if(LsdDecisionmatchactivity.existrecord(session[:user_decision],@lsd_alternatives[0][:id])==1)
      redirect_to edit_lsd_decisionmatchactivity_path(session[:user_decision])
    else
      @user_login = session[:user_login]
      @decision_name = session[:user_decisionName]
      @decisionId = session[:user_decision]

      @lsd_decisionmatchactivity = LsdDecisionmatchactivity.new
      @lsd_activities = LsdFavoriteactivity.list_all(session[:user_id])

      @simonBubbleSays = "To make sure I don't send a snow bunny to the desert or a city boy to the farm, I carefully compare your alternatives with all your hobbies and pastimes."
      @jQuery = "new_lsd_decisionmatchactivity"

      #verify if life profile has data for using the life match tool
      @hidden_tools = Hash.new
      LsdDecision.hide_tools(@decisionId, @hidden_tools)

      #verify next tool
      if(@hidden_tools["hide_pointofview"]==0) #point of view tool is selected
         @next_section = "Match_Points_of_View.title_match_factspoints"
      else
         @next_section = "Decision_Processing.title_goTo"
      end

      respond_to do |format|
        format.html # new.html.erb
        format.xml  { render :xml => @lsd_decisionmatchactivity }
      end
    end
  end

  # GET /lsd_decisionmatchactivities/1/edit
  def edit
    @lsd_decisionmatchactivity = LsdDecisionmatchactivity.list_all(params[:id])
    @lsd_activities = LsdFavoriteactivity.list_all(session[:user_id])
    @lsd_alternatives = LsdDecisionalternative.list_all(session[:user_decision])

    @matchActivities = @lsd_decisionmatchactivity.each_with_object({}) do |match, hash|
      hash[match.lsd_decisionalternatives_id] = match.dma_activities
    end

    @simonBubbleSays = "To make sure I don't send a snow bunny to the desert or a city boy to the farm, I carefully compare your alternatives with all your hobbies and pastimes."
    @jQuery = "edit_lsd_decisionmatchactivity_#{session[:user_decision]}"
    @hidden_tools = LsdDecision.hide_tools(session[:user_decision])
  end

  # POST /lsd_decisionmatchactivities
  def create
    params[:alternatives].split(":").each do |alternative|
      total = 0
      activities = params[:activities].split(":")
      value = activities.size

      activities.each do |activity|
        total += value if params[alternative].present? && params[alternative].include?(activity)
        value -= 1
      end

      dma_activities = params[alternative]&.join(":")
      @lsd_decisionmatchactivity = LsdDecisionmatchactivity.new(decisionmatchactivity_params.merge(
        lsd_decisionalternatives_id: alternative, dma_activities: dma_activities
      ))

      if @lsd_decisionmatchactivity.save
        LsdDecisionlifematch.updateAlternativeActivityTotal(alternative, total)
        session[:user_decisionNavigation][9] = 1
        LsdDecision.updateSectionCreated(session[:user_decisionNavigation], session[:user_decision])
      else
        return redirect_to new_lsd_decisionmatchactivity_path
      end
    end

    update_decision_tools_and_redirect
  end

  # PUT /lsd_decisionmatchactivities/1
  def update
    params[:alternatives].split(":").each do |alternative|
      total = 0
      value = params[:activities].split(":").size

      params[:activities].split(":").each do |activity|
        total += value if params[alternative].present? && params[alternative].include?(activity)
        value -= 1
      end

      dma_activities = params[alternative]&.join(":")
      LsdDecisionmatchactivity.updateActivitiesMatch(dma_activities, alternative)

      if LsdDecisionmatchactivity.existrecord(session[:user_decision], alternative) == 0
        @lsd_decisionmatchactivity = LsdDecisionmatchactivity.new(decisionmatchactivity_params.merge(
          lsd_decisionalternatives_id: alternative, dma_activities: dma_activities
        ))
        @lsd_decisionmatchactivity.save
      end

      LsdDecisionlifematch.updateAlternativeActivityTotal(alternative, total)
    end

    params[:comeback].to_s == "1" ? redirect_to(lsd_decisions_path) : update_decision_tools_and_redirect
  end

  # DELETE /lsd_decisionmatchactivities/1
  def destroy
    @lsd_decisionmatchactivity = LsdDecisionmatchactivity.find(params[:id])
    @lsd_decisionmatchactivity.destroy

    respond_to do |format|
      format.html { redirect_to lsd_decisionmatchactivities_url }
    end
  end

  private

  def verify_user
    check = LsdUser.check_session(session[:user_id], t("Emailer.simonURL"))
    if check != 0
      flash[:check_session] = 1
      redirect_to check
    end
  end

  def set_decision_data
    @user_login = session[:user_login]
    @decisionName = session[:user_decisionName]
    @decisionId = session[:user_decision]
    @lsd_alternatives = LsdDecisionalternative.list_all(@decisionId)
  end

  def decisionmatchactivity_params
    params.require(:lsd_decisionmatchactivity).permit(:lsd_decisions_id, :lsd_decisionalternatives_id, :dma_activities)
  end

  def update_decision_tools_and_redirect
    if session[:user_decisionNewTools][1] == 1
      session[:user_decisionNewTools][1] = 0
      LsdDecision.updateDecisionNewTools(session[:user_decisionNewTools], session[:user_decision])
    end

    @hidden_tools = LsdDecision.hide_tools(session[:user_decision])
    if @hidden_tools["hide_pointofview"] == 0
      redirect_to LsdDecisionpointofview.count_records(session[:user_decision]) > 0 ?
        edit_lsd_decisionpointofview_path(session[:user_decision]) :
        new_lsd_decisionpointofview_path
    else
      session[:factorflag] == 1 ?
        redirect_to(new_lsd_decisionscorefactor_path) :
        redirect_to("#{lsd_decisions_path}/show/simonsays")
    end
  end
end
