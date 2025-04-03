class LsdCurrentsituationsController < ApplicationController
  before_action :verify_user
    protect_from_forgery except: [ :create, :update, :destroy ]

  # GET /lsd_currentsituations
  def index
    redirect_to "/"
  end

  # GET /lsd_currentsituations/1
  def show
    redirect_to "/"
  end

  # GET /lsd_currentsituations/new
  def new
    if LsdCurrentsituation.count_records(session[:user_id]) >0
      redirect_to lsd_currentsituations_path + "/#{session[:user_id]}/edit"
    else
      @lsd_currentsituation = LsdCurrentsituation.new
      @user_login = session[:user_login]
      @locale = session[:locale]

      respond_to do |format|
        format.html # new.html.erb
        format.xml  { render xml: @lsd_currentsituation }
      end
    end
  end

  # GET /lsd_currentsituations/1/edit
  def edit
    @user_id = session[:user_id]
    @user_login = session[:user_login]
    @locale = session[:locale]
    @lsd_currentsituation = LsdCurrentsituation.where(lsd_users_id: params[:id])
  end

  # POST /lsd_currentsituations
  def create
    @lsd_currentsituation = LsdCurrentsituation.new(
      currentsituation_params.merge(lsd_users_id: session[:user_id], cs_importancelevel: 1)
    )
  
    if Array(currentsituation_params[:cs_currentsituation]).all?(&:blank?)
      flash[:alert] = "Please add at least one Situation."
      redirect_to new_lsd_currentsituation_path and return
    end
  
    create_additional_situations if params[:new_from_edit].blank?
  
    respond_to do |format|
      if @lsd_currentsituation.save
        save_additional_situations if params[:new_from_edit].blank?
  
        if params[:comeback] == "1"
          # Fix: Pass `1` (integer) instead of a string
          LsdUser.update_comeback(1, session[:user_id])
          format.html { redirect_to '/lsd_lifeprofiles/show' }
        else
          format.html { redirect_to new_lsd_personalitytype_path }
        end
      else
        puts "Validation failed: #{@lsd_currentsituation.errors.full_messages.join(", ")}"
        format.html { render :new }
      end
    end
  end

  # PUT /lsd_currentsituations/1
  def update
    @actual_situations = params[:actual_situations].split("|") # _|id|id|...
    @actual_situations.delete_at(0) # Remove the first empty element

  # Check if all updated situations are blank
  if @actual_situations.all? { |situation_id| params[:"lsd_currentsituation_#{situation_id}"].strip.blank? }
    flash[:alert] = "Please add at least one Situation."
    redirect_to edit_lsd_currentsituation_path and return
  end

    # Update existing situations
    importance = 1
    @actual_situations.each do |situation_id|
      @lsd_situation = LsdCurrentsituation.find(situation_id)

      if params[:"lsd_currentsituation_#{situation_id}"].strip.blank?
        @lsd_situation.destroy
        LsdDecision.closeDecision(session[:user_id])
      else
        @lsd_situation.update!(
          cs_currentsituation: params[:"lsd_currentsituation_#{situation_id}"],
          cs_importancelevel: importance
        )
        importance += 1
      end
    end

    # Create new situations
    ((@actual_situations.size + 1)..3).each do |i|
      next if params[:"new_lsd_currentsituation_#{i}"].strip.blank?

      LsdCurrentsituation.create!(
        lsd_users_id: session[:user_id],
        cs_currentsituation: params[:"new_lsd_currentsituation_#{i}"],
        cs_importancelevel: i
      )
    end

    LsdDecision.closeDecision(session[:user_id])

    # Ensure comeback is set to a valid ENUM value
    comeback_value = params[:comeback].to_s == "1" ? "lsd_currentsituations" : "lsd_lifeprofiles"

    LsdUser.update_comeback(comeback_value, session[:user_id]) # ✅ Pass ENUM directly

    redirect_to params[:comeback].to_s == "1" ? lsd_decisions_path : "#{lsd_lifeprofiles_path}/show"
  end


  # DELETE /lsd_currentsituations/1
  def destroy
    @lsd_currentsituation = LsdCurrentsituation.find(params[:id])
    @lsd_currentsituation.destroy
    LsdDecision.closeDecision(session[:user_id])
    LsdUser.update_comeback("'lsd_lifeprofiles'", session[:user_id])
    respond_to do |format|
      format.html { redirect_to lsd_currentsituations_path+"/"+session[:user_id].to_s+"/edit" }
      format.xml  { head :ok }
    end
  end


  private

  def set_user_session
    @user_id = session[:user_id]
    @user_login = session[:user_login]
    @locale = session[:locale]
  end

  def currentsituation_params
    params.require(:lsd_currentsituation).permit(:cs_currentsituation, :cs_importancelevel, :lsd_users_id)
  end

  def create_additional_situations
    @additional_situations = []

    %w[situation2 situation3].each_with_index do |situation, index|
      next if params[:lsd_currentsituation][situation].blank?

      new_situation = LsdCurrentsituation.new(
        lsd_users_id: session[:user_id],
        cs_currentsituation: params[:lsd_currentsituation][situation], # Use nested param
        cs_importancelevel: index + 2
      )

      @additional_situations << new_situation
    end
  end

  def save_additional_situations
      @additional_situations.each(&:save) if @additional_situations.present?
  end
end
