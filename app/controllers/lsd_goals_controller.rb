class LsdGoalsController < ApplicationController
  before_action :verify_user
  before_action :set_lsd_goal, only: [ :edit, :update, :destroy ]
  before_action :set_user_session_info

  # GET /lsd_goals
  def index
    redirect_to "/"
  end

  # GET /lsd_goals/1
  def show
    redirect_to "/"
  end

  # GET /lsd_goals/new/helplist
  def helplist
    @count_goals = LsdGoal.where(lsd_users_id: session[:user_id]).count
    render :helplist
  end

  # GET /lsd_goals/new
  def new
    @count_goals = LsdGoal.count_records(session[:user_id])
    if @count_goals == 0
      @lsd_goal = LsdGoal.new
      render :new
    else
      redirect_to edit_lsd_goal_path(session[:user_id])
    end
  end

  # GET /lsd_goals/1/edit
  def edit
    @back_url = lsd_lifeprofiles_path + "/show"
  end

  # POST /lsd_goals
  def create
    @lsd_goal = LsdGoal.new(lsd_goal_params.merge(lsd_users_id: session[:user_id], g_importance: params[:g_importance] || 1))

    if params[:new_from_edit].nil?
      create_additional_goals
    end

    if @lsd_goal.save
      handle_redirect_after_create
    else
      render :new
    end
  end

  # PUT /lsd_goals/1
  def update
    update_existing_goals
    create_new_goals

    LsdDecision.closeDecision(session[:user_id])

    if params[:comeback].to_s == "1"
      LsdUser.update_comeback("'lsd_goals'", session[:user_id])
      redirect_to lsd_decisions_path
    else
      LsdUser.update_comeback("'lsd_lifeprofiles'", session[:user_id])
      redirect_to lsd_lifeprofiles_path + "/show"
    end
  end

  # DELETE /lsd_goals/1
  def destroy
    @lsd_goal.destroy
    LsdDecision.closeDecision(session[:user_id])
    redirect_to lsd_goals_path(session[:user_id]) + "/edit"
  end

  private

  def lsd_goal_params
    params.require(:lsd_goal).permit(:g_goals, :g_importance, :g_goalprogress)
  end

  def set_lsd_goal
    @lsd_goal = LsdGoal.find_by(id: params[:id])
    unless @lsd_goal
      flash[:alert] = "The requested goal does not exist."
      redirect_to new_lsd_goal_url
    end
  end

  def set_user_session_info
    @user_login = session[:user_login]
    @locale = session[:locale]
  end


  def create_additional_goals
    2.upto(6) do |i|
      goal_key = "user_goal#{i}"
      progress_key = "user_goal_progress#{i}"

      if params[goal_key].strip.present?
        @lsd_goal = LsdGoal.new(lsd_goal_params.merge(lsd_users_id: session[:user_id], g_goals: params[goal_key], g_goalprogress: params[progress_key], g_importance: i))
        @lsd_goal.save
      end
    end
  end

  def update_existing_goals
    @actual_goals = params[:actual_goals].split("|").drop(1)

    @actual_goals.each do |goal|
      @lsd_goal = LsdGoal.find(goal)
      if params[:"lsd_goal_#{goal}"].strip.empty?
        @lsd_goal.destroy
        LsdDecision.closeDecision(session[:user_id])
      else
        @lsd_goal.update(g_goals: params[:"lsd_goal_#{goal}"], g_goalprogress: params[:"user_goal_progress_#{goal}"])
      end
    end
  end

  def create_new_goals
    (@actual_goals.size + 1).upto(6) do |i|
      new_goal_key = "new_lsd_goal_#{i}"
      progress_key = "new_user_goal_progress_#{i}"

      if params[new_goal_key].strip.present?
        LsdGoal.create(lsd_goal_params.merge(lsd_users_id: session[:user_id], g_goals: params[new_goal_key], g_goalprogress: params[progress_key], g_importance: i))
      end
    end
  end

  def handle_redirect_after_create
    if params[:new_from_edit].nil?
      handle_goals_save_redirect
    else
      format.html { redirect_to lsd_goals_path + "/#{session[:user_id]}/edit" }
    end
  end

  def handle_goals_save_redirect
    if params[:user_goal2].strip.present?
      @lsd_goal2.save
    end

    # Repeat for other goals...

    if params[:comeback].to_s == "1"
      LsdUser.update_comeback("'lsd_goals'", session[:user_id])
      redirect_to lsd_decisions_path
    else
      redirect_to lsd_currentsituations_path + "/new"
    end
  end
end
