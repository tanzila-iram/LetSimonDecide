class LsdCurrentsituationsController < ApplicationController
  before_action :verify_user
  before_action :set_lsd_currentsituation, only: [ :show, :edit, :update, :destroy ]

  # GET /lsd_currentsituations
  def index
    redirect_to root_path
  end

  # GET /lsd_currentsituations/1
  def show
    redirect_to root_path
  end

  # GET /lsd_currentsituations/new
  def new
    if LsdCurrentsituation.count_records(session[:user_id]) > 0
      redirect_to edit_lsd_currentsituation_path(session[:user_id])
    else
      @lsd_currentsituation = LsdCurrentsituation.new
    end
  end

  # GET /lsd_currentsituations/1/edit
  def edit
  end

  # POST /lsd_currentsituations
  def create
    @lsd_currentsituation = LsdCurrentsituation.new(lsd_currentsituation_params)
    @lsd_currentsituation.lsd_users_id = session[:user_id]
    @lsd_currentsituation.cs_importancelevel = 1

    if @lsd_currentsituation.save
      handle_additional_situations
      redirect_after_save
    else
      render :new
    end
  end

  # PATCH/PUT /lsd_currentsituations/1
  def update
    update_actual_situations
    create_new_situations
    LsdDecision.closeDecision(session[:user_id])
    redirect_after_update
  end

  # DELETE /lsd_currentsituations/1
  def destroy
    @lsd_currentsituation.destroy
    LsdDecision.closeDecision(session[:user_id])
    LsdUser.update_comeback("'lsd_lifeprofiles'", session[:user_id])
    redirect_to edit_lsd_currentsituation_path(session[:user_id])
  end

  private

  def verify_user
    check = LsdUser.check_session(session[:user_id], t("Emailer.simonURL"))
    if check == 0
      flash[:check_session] = 1
      redirect_to check
    end
  end

  def set_lsd_currentsituation
    @lsd_currentsituation = LsdCurrentsituation.find(params[:id])
  end

  def lsd_currentsituation_params
    params.require(:lsd_currentsituation).permit(:lsd_users_id, :cs_currentsituation, :cs_importancelevel)
  end

  def handle_additional_situations
    (2..3).each do |i|
      next unless params["situation#{i}"].present?

      situation = LsdCurrentsituation.new(
        lsd_currentsituation_params.merge(
          cs_currentsituation: params["situation#{i}"].strip,
          cs_importancelevel: i,
          lsd_users_id: session[:user_id]
        )
      )
      situation.save
    end
  end

  def update_actual_situations
    params[:actual_situations].split("|").reject(&:blank?).each_with_index do |id, index|
      situation = LsdCurrentsituation.find(id)
      situation_params = params.require(":lsd_currentsituation_#{id}").permit(:cs_currentsituation)
      if situation_params[:cs_currentsituation].blank?
        situation.destroy
      else
        situation.update(cs_currentsituation: situation_params[:cs_currentsituation], cs_importancelevel: index + 1)
      end
    end
  end

  def create_new_situations
    (1..3).each do |i|
      next unless params[":new_lsd_currentsituation_#{i}"].present?

      LsdCurrentsituation.create(
        lsd_users_id: session[:user_id],
        cs_currentsituation: params[":new_lsd_currentsituation_#{i}"].strip,
        cs_importancelevel: i
      )
    end
  end

  def redirect_after_save
    if params[:comeback].to_s == "1"
      LsdUser.update_comeback("'lsd_currentsituations'", session[:user_id])
      redirect_to lsd_decisions_path
    else
      redirect_to new_lsd_personalitytype_path
    end
  end

  def redirect_after_update
    if params[:comeback].to_s == "1"
      LsdUser.update_comeback("'lsd_currentsituations'", session[:user_id])
      redirect_to lsd_decisions_path
    else
      LsdUser.update_comeback("'lsd_lifeprofiles'", session[:user_id])
      redirect_to lsd_lifeprofiles_path + "/show"
    end
  end
end
