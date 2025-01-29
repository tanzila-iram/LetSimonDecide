class LsdDecisionmatchgoalsController < ApplicationController
  before_action :verify_user
  before_action :set_lsd_decisionmatchgoal, only: [ :edit, :update, :destroy ]
  before_action :set_user_goals_and_decision, only: [ :new, :edit ]

  # GET /lsd_decisionmatchgoals
  def index
    redirect_to root_path
  end

  # GET /lsd_decisionmatchgoals/1
  def show
    redirect_to root_path
  end

  # GET /lsd_decisionmatchgoals/new
  def new
    @lsd_decisionmatchgoal = LsdDecisionmatchgoal.new
    @lsd_alternatives = LsdDecisionalternative.list_all(session[:user_decision])
    @actual_goal = @lsd_usergoals[@count][:id]
    @actual_goal_name = @lsd_usergoals[@count][:g_goals]
    @actual_goal_importance = @lsd_usergoals[@count][:g_importance]

    respond_to do |format|
      format.html
    end
  end

  # GET /lsd_decisionmatchgoals/1/edit
  def edit
    @match_alternatives_list = LsdDecisionmatchgoal.getMatch(@actual_goal, @decision_id)
    @match_alternatives = @match_alternatives_list.split(":")
  end

  # POST /lsd_decisionmatchgoals
  def create
    @lsd_decisionmatchgoal = LsdDecisionmatchgoal.new(decisionmatchgoal_params)

    respond_to do |format|
      if @lsd_decisionmatchgoal.save
        handle_create_response(format)
      else
        format.html { render :new }
      end
    end
  end

  # PUT /lsd_decisionmatchgoals/1
  def update
    @temp = params[:lsd_decisionmatchgoal][:dmg_alternativesmatch].presence || []
    @goalstotal = LsdGoal.count_records(session[:user_id])
    @old_alternatives = params[:matchalternatives].presence || []

    respond_to do |format|
      if @lsd_decisionmatchgoal.update(decisionmatchgoal_params)
        handle_update_response(format)
      else
        format.html { render :edit }
      end
    end
  end

  # DELETE /lsd_decisionmatchgoals/1
  def destroy
    @lsd_decisionmatchgoal.destroy

    respond_to do |format|
      format.html { redirect_to lsd_decisionmatchgoals_url }
    end
  end

  private

  def set_lsd_decisionmatchgoal
    @lsd_decisionmatchgoal = LsdDecisionmatchgoal.find(params[:id])
  end

  def decisionmatchgoal_params
    params.require(:lsd_decisionmatchgoal).permit(:lsd_goals_id, :lsd_decisions_id, :dmg_alternativesmatch)
  end

  def set_user_goals_and_decision
    @lsd_usergoals = LsdGoal.list_all(session[:user_id])
    @count = LsdDecisionmatchgoal.count_records(session[:user_decision])
    @decision_id = session[:user_decision]
  end

  def handle_create_response(format)
    @temp = params[:lsd_decisionmatchgoal][:dmg_alternativesmatch].presence || []
    @goalstotal = LsdGoal.count_records(session[:user_id])

    @temp.each do |alternative|
      LsdDecisionlifematch.updateAlternativeGoalTotal(alternative, @goalstotal.to_i - (params[:g_importance].to_i - 1))
    end

    session[:user_decisionNavigation][6] = 1
    LsdDecision.updateSectionCreated(session[:user_decisionNavigation], session[:user_decision])

    if params[:comeback] == "1"
      LsdDecision.update_comeback("'lsd_decisionmatchgoals'", session[:user_decision])
      format.html { redirect_to lsd_decisions_path }
    else
      redirect_based_on_goal_count(format)
    end
  end

  def handle_update_response(format)
    @temp = params[:lsd_decisionmatchgoal][:dmg_alternativesmatch].presence || []
    @goalstotal = LsdGoal.count_records(session[:user_id])
    @old_alternatives = params[:matchalternatives].presence || []

    @total = @goalstotal.to_i - (params[:g_importance].to_i - 1)
    @temp.each do |alternative|
      update_alternatives_for_match(alternative)
    end

    @old_alternatives.each { |alternative| LsdDecisionlifematch.updateAlternativeGoalTotal_set(alternative, @total) }

    if params[:comeback] == "1"
      LsdDecision.update_comeback("'lsd_decisionmatchgoals'", session[:user_decision])
      format.html { redirect_to lsd_decisions_path }
    else
      redirect_based_on_goal_count(format)
    end
  end

  def update_alternatives_for_match(alternative)
    if @old_alternatives.include?(alternative)
      @old_alternatives.delete(alternative)
    else
      LsdDecisionlifematch.updateAlternativeGoalTotal(alternative, @total)
    end
  end

  def redirect_based_on_goal_count(format)
    if LsdDecisionmatchgoal.count_records(session[:user_decision]) == @goalstotal
      format.html { redirect_to new_lsd_decisionmatchsituations_path }
    else
      format.html { redirect_to new_lsd_decisionmatchgoals_path }
    end
  end
end
