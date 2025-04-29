class LsdGoalsController < ApplicationController
  before_action :verify_user
  protect_from_forgery except: [ :create, :update, :destroy ]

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
    @user_login = session[:user_login]
    @locale = session[:locale]

    # returns users regitered goals. The control y by JavaScript
    @count_goals = LsdGoal.count_by_sql([ "SELECT count(id) FROM lsd_goals WHERE lsd_users_id = "+session[:user_id].to_s ])

    respond_to do |format|
      format.html # helplist.html.erb
    end
  end

  # GET /lsd_goals/new
  def new
    # returns users regitered goals. The control y by JavaScript
    @count_goals = LsdGoal.count_records(session[:user_id])
    if @count_goals==0
      @lsd_goal = LsdGoal.new
      @user_login = session[:user_login]
      @locale = session[:locale]

      respond_to do |format|
        format.html # new.html.erb
      end
    else
      redirect_to lsd_goals_path + "/#{session[:user_id]}/edit"
    end # end if
  end

  # GET /lsd_goals/1/edit
  def edit
    @lsd_goal = LsdGoal.where(lsd_users_id: params[:id])
    @user_id = session[:user_id]
    @user_login = session[:user_login]
    @locale = session[:locale]

    @back_url = lsd_lifeprofiles_path + "/show"
  end


  # POST /lsd_goals
  def create
    puts "Received params: #{params.inspect}"

    # Ensure user_id is set
    goal_params = lsd_goal_params.merge(
      lsd_users_id: session[:user_id],
      g_importance: params[:g_importance].presence || 1
    )

    puts "Received params: #{goal_params}"

    # Check if at least one goal is provided
    has_goal = params[:user_goal1].present? ||
               (2..6).any? { |num| params["user_goal#{num}"].present? }

    unless has_goal
      flash[:alert] = "Please add at least 1 Goal"
      redirect_to new_lsd_goal_path and return
    end

    @lsd_goal = LsdGoal.new(goal_params)
    additional_goals = []

    if params[:new_from_edit].nil?
      (2..6).each do |num|
        goal_key = "user_goal#{num}"
        progress_key = "user_goal_progress#{num}"

        if params[goal_key].present?
          puts "Creating additional goal with: #{params[goal_key]}, Progress: #{params[progress_key]}"
          additional_goals << LsdGoal.new(goal_params.merge(
            g_goals: params[goal_key],
            g_goalprogress: params[progress_key],
            g_importance: num
          ))
        end
      end
    end

    respond_to do |format|
      if @lsd_goal.save
        additional_goals.each(&:save)
    
        case params[:commit]&.downcase
        when 'save'
          format.html { redirect_to lsd_lifeprofile_path(id: session[:user_id]) }
        when 'comeback'
          LsdUser.update_comeback("'lsd_goals'", session[:user_id])
          format.html { redirect_to lsd_decisions_path }
        else
          format.html { redirect_to "#{lsd_currentsituations_path}/new" }
        end
      else
        format.html { render action: "new" }
      end
    end
  end

  # PUT /lsd_goals/1
  def update
    # Ensure params[:actual_goals] is present and valid
    if params[:actual_goals].present?
      @actual_goals = params[:actual_goals].split("|").reject(&:blank?)

      has_valid_goal = false
      # Update existing goals
      @actual_goals.each do |goal_id|
        @lsd_goal = LsdGoal.find_by(id: goal_id)
        next unless @lsd_goal

        goal_value = params[:"lsd_goal_#{goal_id}"]&.strip
        if goal_value.blank?
          @lsd_goal.destroy
          LsdDecision.closeDecision(session[:user_id])
        else
          has_valid_goal = true
          @lsd_goal.update!(
            g_goals: goal_value,
            g_goalprogress: params[:"user_goal_progress_#{goal_id}"]
          )
        end
      end
    end

    # Create new goals if present
    (1..6).each do |i|
      goal_value = params[:"new_lsd_goal_#{i}"]&.strip
      next if goal_value.blank?

      has_valid_goal = true
      @lsd_g = LsdGoal.new(lsd_goal_params)
      @lsd_g.assign_attributes(
        lsd_users_id: session[:user_id],
        g_goals: goal_value,
        g_goalprogress: params[:"new_user_goal_progress_#{i}"],
        g_importance: i
      )
      @lsd_g.save!
    end

    # Show an alert if no valid goal exists
    unless has_valid_goal
      flash[:alert] = "Please add at least 1 Goal before updating"
      redirect_to edit_lsd_goal_path and return
    end

    LsdDecision.closeDecision(session[:user_id])

    # Redirect based on comeback parameter
    if params[:comeback].to_s == "1"
      LsdUser.update_comeback("lsd_goals", session[:user_id])
      redirect_to lsd_decisions_path
    else
      LsdUser.update_comeback("lsd_lifeprofiles", session[:user_id])
      redirect_to "#{lsd_lifeprofiles_path}/show"
    end
  end

  # DELETE /lsd_goals/1
  def destroy    
    goal_id = if params[:id].present? && LsdGoal.exists?(params[:id])
                params[:id]
              elsif params[:actual_goals].present?
                params[:actual_goals].split('|').reject(&:blank?).last
              end
  
    if goal_id.present?
      @lsd_goal = LsdGoal.find_by(id: goal_id, lsd_users_id: session[:user_id])
  
      if @lsd_goal
        @lsd_goal.destroy
        Rails.logger.info "Goal #{goal_id} deleted for user #{session[:user_id]}"
      else
        Rails.logger.error "Failed to find goal: ID #{goal_id} for user #{session[:user_id]}"
      end
    else
      Rails.logger.error "No valid goal ID found in params: #{params.inspect}"
    end
  
    LsdDecision.closeDecision(session[:user_id])
  
    respond_to do |format|
      format.html do
        flash[:notice] = "Goal deleted." if @lsd_goal
        flash[:alert] = "Goal not found or you don't have permission." unless @lsd_goal
        redirect_to edit_lsd_goal_path(session[:user_id])
      end
  
      format.json do
        if @lsd_goal
          head :no_content
        else
          render json: { error: "Goal not found or not permitted." }, status: :not_found
        end
      end
    end
  end

  private

  def lsd_goal_params
    params.require(:lsd_goal).permit(:g_goals, :g_goalprogress, :g_importance)
  end
end
