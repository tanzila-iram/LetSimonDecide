class LsdFavoriteactivitiesController < ApplicationController
  before_action :verify_user

  # GET /lsd_favoriteactivities
  def index
    redirect_to "/"
  end

  # GET /lsd_favoriteactivities/1
  def show
    redirect_to "/"
  end

  # GET /lsd_favoriteactivities/new
  def new
    if LsdFavoriteactivity.count_records(session[:user_id]) > 0
      redirect_to edit_lsd_favoriteactivity_path(session[:user_id])
    else
      @lsd_favoriteactivity = LsdFavoriteactivity.new
      @user_login = session[:user_login]
      @locale = session[:locale]
      @jQuery = "new_lsd_favoriteactivity"

      respond_to do |format|
        format.html
      end
    end
  end

  # GET /lsd_favoriteactivities/1/edit
  def edit
    @lsd_favoriteactivity = LsdFavoriteactivity.list_all(session[:user_id])
    @user_login = session[:user_login]
    @locale = session[:locale]
    @jQuery = "edit_lsd_favoriteactivity_#{session[:user_id]}"
  end

  # GET /lsd_favoriteactivities/new/importance
  def importance
    @lsd_favoriteactivity = LsdFavoriteactivity.find_by_lsd_users_id(session[:user_id])
    @lsd_favoriteactivityData = LsdFavoriteactivity.list_all(session[:user_id])
    @user_login = session[:user_login]
    @locale = session[:locale]
    @total_activities = @lsd_favoriteactivityData.size

    @activityList = @lsd_favoriteactivityData.map { |activity| activity[:id].to_s }.join("|")
    @jQuery = "edit_lsd_favoriteactivity_#{@lsd_favoriteactivity[:id]}"
    @back = edit_lsd_favoriteactivity_path(session[:user_id])
  end

  # POST /lsd_favoriteactivities
  def create
    params[:lsd_favoriteactivity][:lsd_users_id] = session[:user_id]
    importance = 6

    # Create the initial activity
    if params[:lsd_favoriteactivity][:fa_name].strip.present?
      params[:lsd_favoriteactivity][:fa_importance] = importance
      @lsd_favoriteactivity = LsdFavoriteactivity.new(favorite_activity_params)
      @lsd_favoriteactivity.save
      importance -= 1
    end

    # Create additional activities
    (2..6).each do |i|
      if params[:"activity#{i}"].strip.present?
        params[:lsd_favoriteactivity][:fa_name] = params[:"activity#{i}"]
        params[:lsd_favoriteactivity][:fa_importance] = importance
        @lsd_fa = LsdFavoriteactivity.new(favorite_activity_params)
        @lsd_fa.save
        importance -= 1
      end
    end

    respond_to do |format|
      if params[:comeback].to_s == "1"
        LsdUser.update_comeback("'lsd_favoriteactivities'", session[:user_id])
        format.html { redirect_to lsd_decisions_path }
      else
        format.html { redirect_to new_importance_lsd_favoriteactivity_path }
      end
    end
  end

  # PUT /lsd_favoriteactivities/1
  def update
    if params[:importance].nil?
      @actual_activities = params[:activities].split("|")
      @actual_activities.shift  # remove the first element

      importance = 6
      @actual_activities.each do |activity|
        @lsd_favoriteactivity = LsdFavoriteactivity.find(activity)
        if params[:"activity_#{activity}"].strip.present?
          @lsd_favoriteactivity.update(fa_name: params[:"activity_#{activity}"], fa_importance: importance)
          importance -= 1
        else
          importance = @lsd_favoriteactivity.fa_importance
          @lsd_favoriteactivity.destroy
          LsdDecision.closeDecision(session[:user_id])
        end
      end

      # Create new activities if needed
      (@actual_activities.size + 1..6).each do |i|
        if params[:"activity#{i}"].strip.present?
          @lsd_fa = LsdFavoriteactivity.new(favorite_activity_params)
          @lsd_fa.lsd_users_id = session[:user_id]
          @lsd_fa.fa_name = params[:"activity#{i}"]
          @lsd_fa.fa_importance = importance
          @lsd_fa.save
          importance -= 1
        end
      end

      LsdDecision.closeDecision(session[:user_id])

      if params[:comeback].to_s == "1"
        LsdUser.update_comeback("'lsd_favoriteactivities'", session[:user_id])
        redirect_to lsd_decisions_path
      else
        LsdUser.update_comeback("'lsd_lifeprofiles'", session[:user_id])
        redirect_to new_importance_lsd_favoriteactivity_path
      end
    else
      update_importance
    end
  end

  # DELETE /lsd_favoriteactivities/1
  def destroy
    @lsd_favoriteactivity = LsdFavoriteactivity.find(params[:id])
    @lsd_favoriteactivity.destroy
    LsdDecision.closeDecision(session[:user_id])

    respond_to do |format|
      format.html { redirect_to lsd_favoriteactivities_url }
    end
  end

  private

  # Strong parameters for creating and updating favorite activities
  def favorite_activity_params
    params.require(:lsd_favoriteactivity).permit(:lsd_users_id, :fa_name, :fa_importance)
  end

  # Update importance of activities
  def update_importance
    importance = params[:importance].to_i
    activities = params[:activities].split("|")

    activities.each_with_index do |activity, index|
      LsdFavoriteactivity.updateimportance(activity, importance - index)
    end

    if params[:comeback].to_s == "1"
      LsdUser.update_comeback("'lsd_favoriteactivities'", session[:user_id])
      redirect_to lsd_decisions_path
    else
      LsdUser.update_comeback("'lsd_lifeprofiles'", session[:user_id])
      redirect_to (LsdDecisionstyle.count_records(session[:user_id]) > 0 ? lsd_lifeprofiles_path("/show") : new_lsd_decisionstyle_path)
    end
  end
end
