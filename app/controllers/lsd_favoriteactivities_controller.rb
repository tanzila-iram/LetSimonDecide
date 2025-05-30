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
    @images_lang = I18n.locale
    if LsdFavoriteactivity.count_records(session[:user_id]) >0
      redirect_to lsd_favoriteactivities_path + "/#{session[:user_id]}/edit"
    else
      @lsd_favoriteactivity = LsdFavoriteactivity.new
      @user_login = session[:user_login]
      @locale = session[:locale]

      @jQuery = "new_lsd_favoriteactivity"

      respond_to do |format|
        format.html # new.html.erb
      end
    end # end if
  end

  # GET /lsd_favoriteactivities/1/edit
  def edit
    @images_lang = I18n.locale
    @lsd_favoriteactivity = LsdFavoriteactivity.where(lsd_users_id: params[:id]).order(fa_importance: :desc).limit(6).to_a
    @selected_activities = @lsd_favoriteactivity.map(&:fa_name) # Extract fa_name values
    @user_login = session[:user_login]
    @locale = session[:locale]
    @jQuery = "edit_lsd_favoriteactivity_#{session[:user_id]}"
  end

  # GET /lsd_favoriteactivities/new/importance
  def importance
    @images_lang = I18n.locale
    @lsd_favoriteactivityData = LsdFavoriteactivity.where(lsd_users_id: session[:user_id])
    @lsd_favoriteactivityData = LsdFavoriteactivity.list_all(session[:user_id])

    # Ensure @lsd_favoriteactivityData is not nil or empty before proceeding
    if @lsd_favoriteactivityData.blank?
      flash[:alert] = "No favorite activities found. Please add at least one."
      redirect_to new_lsd_favoriteactivity_path and return
    end

    @total_activities = @lsd_favoriteactivityData.size
    @activityList = @lsd_favoriteactivityData[0][:id].to_s
    for i in 1 .. @total_activities-1 do
        @activityList = @activityList + "|" + @lsd_favoriteactivityData[i][:id].to_s
    end
    # Ensure @lsd_favoriteactivity is set for form_with
    @lsd_favoriteactivity = @lsd_favoriteactivityData.first || LsdFavoriteactivity.new
  end

  # POST /lsd_favoriteactivities
  def create
    params[:lsd_favoriteactivity][:lsd_users_id] = session[:user_id] # user related id
    importance = 6

    if Array(lsd_favoriteactivity_params[:fa_name]).all?(&:blank?)
      flash[:alert] = "Please add at least one Favorite Activity."
      redirect_to new_lsd_favoriteactivity_path and return
    end

    if params[:lsd_favoriteactivity][:fa_name].strip != ""
      params[:lsd_favoriteactivity][:fa_importance] = importance
      @lsd_favoriteactivity = LsdFavoriteactivity.new(lsd_favoriteactivity_params)

      unless @lsd_favoriteactivity.save
        Rails.logger.debug "ERRORS: #{@lsd_favoriteactivity.errors.full_messages}"
      end

      importance -= 1
    end

    (2..6).each do |i|
      if params[:"activity#{i}"].present? && params[:"activity#{i}"].strip != ""
        params[:lsd_favoriteactivity][:fa_name] = params[:"activity#{i}"]
        params[:lsd_favoriteactivity][:fa_importance] = importance
        @lsd_fa = LsdFavoriteactivity.new(lsd_favoriteactivity_params)

        unless @lsd_fa.save
          Rails.logger.debug "ERRORS: #{@lsd_fa.errors.full_messages}"
        end

        importance -= 1
      end
    end

    respond_to do |format|
      if params[:comeback].to_s == "1"
        LsdUser.update_comeback("'lsd_favoriteactivities'", session[:user_id])
        format.html { redirect_to lsd_decisions_path }
      else
        format.html { redirect_to "#{lsd_favoriteactivities_path}/new/importance" }
      end
    end
  end



  # PUT /lsd_favoriteactivities/1
  # PUT /lsd_favoriteactivities/1.xml
  def update
    if params[:importance].nil? # come from update favorite activities form
      # Split the activities parameter into an array of IDs
      @actual_activities = params[:activities].to_s.split("|")
      @actual_activities.delete("") # Remove empty strings

      # Check if there are any activities selected
      if  @actual_activities.all?(&:blank?)
        flash[:alert] = "Please add at least one favorite activity."
        redirect_to edit_lsd_favoriteactivity_path and return
      end

      # Update existing activities with the correct importance based on their order
      @actual_activities.each_with_index do |activity_id, index|
        @lsd_favoriteactivity = LsdFavoriteactivity.find_by(id: activity_id)
        if @lsd_favoriteactivity && params[:"activity_#{activity_id}"]&.strip != ""
          @lsd_favoriteactivity.fa_name = params[:"activity_#{activity_id}"]
          @lsd_favoriteactivity.fa_importance = @actual_activities.size - index # Assign importance based on order
          @lsd_favoriteactivity.save!
        else
          # If the activity name is empty, destroy the activity
          @lsd_favoriteactivity&.destroy
          LsdDecision.closeDecision(session[:user_id])
        end
      end

      # Create new activities if there are fewer than 6
      (1..6).each do |i|
        if params[:"activity#{i}"]&.strip != ""
          unless @actual_activities.any? { |id| params[:"activity#{i}"] == LsdFavoriteactivity.find_by(id: id)&.fa_name }
            @lsd_fa = LsdFavoriteactivity.new(lsd_favoriteactivity_params)
            @lsd_fa.lsd_users_id = session[:user_id]
            @lsd_fa.fa_name = params[:"activity#{i}"]
            @lsd_fa.fa_importance = @actual_activities.size + 1 # Assign importance for new activities
            @lsd_fa.save
          end
        end
      end

      LsdDecision.closeDecision(session[:user_id])

      if params[:comeback].to_s == "1"
        LsdUser.update_comeback("lsd_favoriteactivities", session[:user_id])
        redirect_to lsd_decisions_path
      else
        LsdUser.update_comeback("lsd_lifeprofiles", session[:user_id])
        redirect_to lsd_favoriteactivities_path + "/new/importance"
      end
    else
      # Handle importance update (existing logic)
      importance = params[:importance].to_i
      activities = params[:activities].split("|")
      (1..params[:importance].to_i).each do |i|
        LsdFavoriteactivity.updateimportance(activities[i - 1], importance)
        importance -= 1
      end

      if params[:comeback].to_s == "1"
        LsdUser.update_comeback("lsd_favoriteactivities", session[:user_id])
        redirect_to lsd_decisions_path
      else
        LsdUser.update_comeback("lsd_lifeprofiles", session[:user_id])
        if LsdDecisionstyle.count_records(session[:user_id]) > 0
          redirect_to lsd_lifeprofiles_path + "/show"
        else
          redirect_to new_lsd_decisionstyle_path
        end
      end
    end
  end

  # DELETE /lsd_favoriteactivities/1
  def destroy
    @lsd_favoriteactivity = LsdFavoriteactivity.find(params[:id])
    @lsd_favoriteactivity.destroy
    LsdDecision.closeDecision(session[:user_id])

    respond_to do |format|
      format.html { redirect_to(lsd_favoriteactivities_url) }
      format.xml  { head :ok }
    end
  end

  private

  def lsd_favoriteactivity_params
    params.require(:lsd_favoriteactivity).permit(:lsd_users_id, :fa_name, :fa_importance)
  end
end
