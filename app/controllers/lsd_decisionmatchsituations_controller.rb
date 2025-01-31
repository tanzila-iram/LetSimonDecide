class LsdDecisionmatchsituationsController < ApplicationController
  before_action :verify_user

  # GET /lsd_decisionmatchsituations
  def index
    redirect_to root_path
  end

  # GET /lsd_decisionmatchsituations/1
  def show
    redirect_to root_path
  end

  # GET /lsd_decisionmatchsituations/new
  def new
    @lsd_situations = LsdCurrentsituation.list_all(session[:user_id])
    @count = LsdDecisionmatchsituation.count_records(session[:user_decision])

    if @lsd_situations.size == @count
      @lsd_decisionmatchsituation = LsdDecisionmatchsituation.list_all(session[:user_decision])
      redirect_to edit_lsd_decisionmatchsituation_path(@lsd_decisionmatchsituation[0][:lsd_currentsituations_id])
    else
      initialize_new_decision_match
      respond_to do |format|
        format.html
      end
    end
  end

  # GET /lsd_decisionmatchsituations/1/edit
  def edit
    initialize_edit_decision_match
  end

  # POST /lsd_decisionmatchsituations
  def create
    @temp = params[:lsd_decisionmatchsituation][:dms_alternativesmatch] || []
    @situationtotal = LsdCurrentsituation.count_records(session[:user_id])

    params[:lsd_decisionmatchsituation][:lsd_decisions_id] = session[:user_decision]
    params[:lsd_decisionmatchsituation][:dms_alternativesmatch] = @temp.join(":") unless @temp.empty?

    @lsd_decisionmatchsituation = LsdDecisionmatchsituation.new(lsd_decisionmatchsituation_params)

    respond_to do |format|
      if @lsd_decisionmatchsituation.save
        process_alternatives_match(@temp, @situationtotal)
        navigate_after_save(format)
      else
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  # PUT /lsd_decisionmatchsituations/1
  def update
    @temp = params[:lsd_decisionmatchsituation][:dms_alternativesmatch] || []
    @old_alternatives = params[:matchalternatives].to_s.split(":")
    @situationtotal = LsdCurrentsituation.count_records(session[:user_id])
    @total = @situationtotal - (params[:cs_importance].to_i - 1)

    respond_to do |format|
      if LsdDecisionmatchsituation.updateSituationMatch(@temp.join(":"), params[:id], session[:user_decision])
        update_alternatives_match(@temp, @old_alternatives, @total)
        navigate_after_update(format)
      else
        format.html { redirect_to edit_lsd_decisionmatchsituation_path(params[:id]), status: :unprocessable_entity }
      end
    end
  end

  # DELETE /lsd_decisionmatchsituations/1
  def destroy
    @lsd_decisionmatchsituation = LsdDecisionmatchsituation.find(params[:id])
    @lsd_decisionmatchsituation.destroy

    respond_to do |format|
      format.html { redirect_to lsd_decisionmatchsituations_url, status: :see_other }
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

  def lsd_decisionmatchsituation_params
    params.require(:lsd_decisionmatchsituation).permit(:dms_alternativesmatch, :lsd_decisions_id)
  end

  def initialize_new_decision_match
    @user_login = session[:user_login]
    @decisionName = session[:user_decisionName]
    @decisionId = session[:user_decision]
    @lsd_decisionmatchsituation = LsdDecisionmatchsituation.new
    @lsd_alternatives = LsdDecisionalternative.list_all(@decisionId)
    current_situation = @lsd_situations[@count]
    @actualSituation = current_situation[:id]
    @actualSituation_name = current_situation[:cs_currentsituation]
    @actualSituation_importance = current_situation[:cs_importancelevel]
    @simonBubbleSays = "matchsituations"
    @jQuery = "new_lsd_decisionmatchsituation"
    @hidden_tools = {}
    LsdDecision.hide_tools(@decisionId, @hidden_tools)
    @back_url = @count.zero? ? new_lsd_decisionmatchgoal_path : edit_lsd_decisionmatchsituation_path(@lsd_situations[@count - 1][:id])
  end

  def initialize_edit_decision_match
    @user_login = session[:user_login]
    @decisionName = session[:user_decisionName]
    @decisionId = session[:user_decision]
    @lsd_situations = LsdCurrentsituation.list_all(session[:user_id])
    @lsd_alternatives = LsdDecisionalternative.list_all(@decisionId)
    @actualSituation = params[:id]
    situation_info = LsdCurrentsituation.find(@actualSituation)
    @actualSituation_name = situation_info.cs_currentsituation
    @actualSituation_importance = situation_info.cs_importancelevel
    @matchAlternatives_list = LsdDecisionmatchsituation.getMatch(@actualSituation, @decisionId)
    @matchAlternatives = @matchAlternatives_list.to_s.split(":")
    @simonBubbleSays = "matchsituations"
    @jQuery = "edit_lsd_decisionmatchsituation_#{@actualSituation}"
    @hidden_tools = {}
    LsdDecision.hide_tools(@decisionId, @hidden_tools)
  end

  def process_alternatives_match(temp, situationtotal)
    temp.each do |alternative|
      LsdDecisionlifematch.updateAlternativeSituationTotal(alternative, situationtotal - (params[:cs_importance].to_i - 1))
    end
    session[:user_decisionNavigation][7] = 1
    LsdDecision.updateSectionCreated(session[:user_decisionNavigation], session[:user_decision])
  end

  def navigate_after_save(format)
    if params[:comeback] == "1"
      LsdDecision.update_comeback("'lsd_decisionmatchsituations'", session[:user_decision])
      format.html { redirect_to lsd_decisions_path }
    else
      if LsdDecisionmatchsituation.count_records(session[:user_decision]) == @situationtotal
        format.html { redirect_to new_lsd_decisionmatchpersonalities_path }
      else
        format.html { redirect_to new_lsd_decisionmatchsituation_path }
      end
    end
  end

  def update_alternatives_match(temp, old_alternatives, total)
    temp.each do |alternative|
      if old_alternatives.include?(alternative)
        old_alternatives.delete(alternative)
      else
        LsdDecisionlifematch.updateAlternativeSituationTotal(alternative, total)
      end
    end
    old_alternatives.each do |alternative|
      LsdDecisionlifematch.updateAlternativeSituationTotal_set(alternative, total)
    end
  end

  def navigate_after_update(format)
    situations_array = params[:situations].split("|")
    situation_index = situations_array.index(params[:id])
    LsdDecision.update_comeback("'lsd_decisionmatchsituations'", session[:user_decision])
    if situation_index == situations_array.size - 1
      if LsdDecisionmatchpersonality.existrecord(session[:user_decision]).positive?
        format.html { redirect_to edit_lsd_decisionmatchpersonality_path(session[:user_decision]) }
      else
        format.html { redirect_to new_lsd_decisionmatchpersonality_path }
      end
    else
      if LsdDecisionmatchsituation.count_records(session[:user_decision]) < @situationtotal
        format.html { redirect_to new_lsd_decisionmatchsituation_path }
      else
        format.html { redirect_to edit_lsd_decisionmatchsituation_path(situations_array[situation_index + 1]) }
      end
    end
  end
end
