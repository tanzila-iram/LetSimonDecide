class LsdDecisionactionplansController < ApplicationController
  before_action :verify_user

  # GET /lsd_decisionactionplans
  def index
    redirect_to root_path
  end

  # GET /lsd_decisionactionplans/1
  def show
    redirect_to root_path
  end

  # GET /lsd_decisionactionplans/new
  def new
    @lsd_decisionactionplan = LsdDecisionactionplan.new
    @lsd_decision_info = LsdDecision.get_for_action_plan(session[:user_decision])

    @best_alternative = if @lsd_decision_info.d_bestoption == -1
      "<span class=\"bold\">#{t('section.My_Decisions.txt_upps_tie')}</span>"
    else
      @lsd_decision_info.da_name
    end

    format_date(@lsd_decision_info.d_creationdate)

    set_user_session_info

    @jQuery = "new_lsd_decisionactionplan"
  end

  # GET /lsd_decisionactionplans/1/edit
  def edit
    @lsd_decisionactionplan = LsdDecisionactionplan.find_by(lsd_decisions_id: session[:user_decision])
    @lsd_decision_info = LsdDecision.get_for_action_plan(session[:user_decision])

    @best_alternative = if @lsd_decision_info.d_bestoption == -1
      "<span class=\"bold\">#{t('section.My_Decisions.txt_upps_tie')}</span>"
    else
      @lsd_decision_info.da_name
    end

    format_date(@lsd_decision_info.d_creationdate)

    deserialize_action_plan_attributes(@lsd_decisionactionplan)

    set_user_session_info

    @send_email_ok = flash[:emailok].nil? ? 0 : 1
    @jQuery = "edit_lsd_decisionactionplan_#{@lsd_decisionactionplan.id}"
  end

  # POST /lsd_decisionactionplans
  def create
    action_plan_params = lsd_decisionactionplan_params
    action_plan_params[:lsd_decisions_id] = session[:user_decision]

    serialized_attributes = serialize_action_plan_attributes(params)
    action_plan_params.merge!(serialized_attributes)

    @lsd_decisionactionplan = LsdDecisionactionplan.new(action_plan_params)

    if @lsd_decisionactionplan.save
      LsdDecision.update_action_plan(session[:user_decision])
      redirect_to edit_lsd_decisionactionplan_path(session[:user_decision])
    else
      redirect_to new_lsd_decisionactionplan_path
    end
  end

  # PUT /lsd_decisionactionplans/1
  def update
    @lsd_decisionactionplan = LsdDecisionactionplan.find(params[:id])
    serialized_attributes = serialize_action_plan_attributes(params)

    if @lsd_decisionactionplan.update(serialized_attributes)
      if params[:comeback].to_s == "1"
        redirect_to edit_lsd_decisionactionplan_path(session[:user_decision])
      else
        redirect_to lsd_decisions_path
      end
    else
      render :edit
    end
  end

  # DELETE /lsd_decisionactionplans/1
  def destroy
    @lsd_decisionactionplan = LsdDecisionactionplan.find(params[:id])
    @lsd_decisionactionplan.destroy
    redirect_to lsd_decisionactionplans_url
  end

  private

  def lsd_decisionactionplan_params
    params.require(:lsd_decisionactionplan).permit(:lsd_decisions_id, :ap_what, :ap_when, :ap_who, :ap_status)
  end

  def verify_user
    # Assuming this method checks user session and redirects accordingly
  end

  def format_date(date)
    temp = date.to_s(:db).split(" ")
    temp2 = temp[0].split("-")
    month_names = t("date.month_names")

    if session[:locale].to_s == "en-US"
      suffix = case temp2[2].to_s
      when "01" then "st"
      when "02" then "nd"
      when "03" then "rd"
      else "th"
      end
      @decision_create_date = "#{month_names[temp2[1].to_i]} #{temp2[2]}#{suffix} - #{temp2[0]}"
    else
      @decision_create_date = "#{month_names[temp2[1].to_i]} #{temp2[2]} - #{temp2[0]}"
    end
  end

  def set_user_session_info
    @user_login = session[:user_login]
    @user_public_name = session[:user_publicname]
    @decision_name = session[:user_decisionName]
    @simon_bubble_says = "actionplan"
    @locale = session[:locale]
  end

  def serialize_action_plan_attributes(params)
    what_arr = {}
    when_arr = {}
    who_arr = {}
    status_arr = {}

    LsdDecisionactionplan.do_hash(params, what_arr, when_arr, who_arr, status_arr, params[:form_type])

    {
      ap_what: Marshal.dump(what_arr),
      ap_when: Marshal.dump(when_arr),
      ap_who: Marshal.dump(who_arr),
      ap_status: Marshal.dump(status_arr)
    }
  end

  def deserialize_action_plan_attributes(action_plan)
    @all_what = LsdDecisionactionplan.deserialize(action_plan.ap_what)
    @all_when = LsdDecisionactionplan.deserialize(action_plan.ap_when)
    @all_who = LsdDecisionactionplan.deserialize(action_plan.ap_who)
    @all_status = LsdDecisionactionplan.deserialize(action_plan.ap_status)
  end
end
