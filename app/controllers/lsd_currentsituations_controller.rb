class LsdCurrentsituationsController < ApplicationController
  before_action :set_user_session, only: %i[new edit update]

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
    if LsdCurrentsituation.count_records(session[:user_id]).positive?
      redirect_to edit_lsd_currentsituation_path(session[:user_id])
    else
      @lsd_currentsituation = LsdCurrentsituation.new

      respond_to do |format|
        format.html # new.html.erb
      end
    end
  end

  # GET /lsd_currentsituations/1/edit
  def edit
    @lsd_currentsituation = LsdCurrentsituation.getresume_record(@user_id) || []
  end

  # POST /lsd_currentsituations
  def create
    @lsd_currentsituation = LsdCurrentsituation.new(currentsituation_params.merge(lsd_users_id: session[:user_id], cs_importancelevel: 1))

    if params[:new_from_edit].blank?
      create_additional_situations
    end

    respond_to do |format|
      if @lsd_currentsituation.save
        save_additional_situations if params[:new_from_edit].blank?

        if params[:comeback].to_s == "1"
          LsdUser.updateComeback("'lsd_currentsituations'", session[:user_id])
          format.html { redirect_to lsd_decisions_path }
        else
          format.html { redirect_to new_lsd_personalitytype_path }
        end
      else
        format.html { render :new }
      end
    end
  end

  # PUT /lsd_currentsituations/1
  def update
    actual_situations = params[:actual_situations].split("|").drop(1)
    update_existing_situations(actual_situations)
    create_new_situations(actual_situations.size + 1)

    LsdDecision.closeDecision(session[:user_id])

    if params[:comeback].to_s == "1"
      LsdUser.updateComeback("'lsd_currentsituations'", session[:user_id])
      redirect_to lsd_decisions_path
    else
      LsdUser.updateComeback("'lsd_lifeprofiles'", session[:user_id])
      redirect_to "#{lsd_lifeprofiles_path}/show"
    end
  end

  # DELETE /lsd_currentsituations/1
  def destroy
    LsdCurrentsituation.find(params[:id]).destroy
    LsdDecision.closeDecision(session[:user_id])
    LsdUser.updateComeback("'lsd_lifeprofiles'", session[:user_id])

    respond_to do |format|
      format.html { redirect_to edit_lsd_currentsituation_path(session[:user_id]) }
      format.xml { head :ok }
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
    %w[situation2 situation3].each_with_index do |situation, index|
      next if params[situation].strip.blank?

      new_situation = LsdCurrentsituation.new(currentsituation_params.merge(cs_currentsituation: params[situation], cs_importancelevel: index + 2))
      instance_variable_set("@lsd_currentsituation#{index + 2}", new_situation)
    end
  end

  def save_additional_situations
    [ @lsd_currentsituation2, @lsd_currentsituation3 ].each do |situation|
      situation&.save
    end
  end

  def update_existing_situations(actual_situations)
    actual_situations.each_with_index do |situation, index|
      lsd_situation = LsdCurrentsituation.find(situation)
      if params["lsd_currentsituation_#{situation}"].strip.blank?
        lsd_situation.destroy
        LsdDecision.closeDecision(session[:user_id])
      else
        lsd_situation.update!(cs_currentsituation: params["lsd_currentsituation_#{situation}"], cs_importancelevel: index + 1)
      end
    end
  end

  def create_new_situations(start_index)
    (start_index..3).each do |i|
      next if params["new_lsd_currentsituation_#{i}"].strip.blank?

      LsdCurrentsituation.create!(
        currentsituation_params.merge(
          lsd_users_id: session[:user_id],
          cs_currentsituation: params["new_lsd_currentsituation_#{i}"],
          cs_importancelevel: i
        )
      )
    end
  end
end
