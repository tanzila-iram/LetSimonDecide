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
    if(@lsd_situations.size == @count)
      @lsd_decisionmatchsituation = LsdDecisionmatchsituation.list_all(session[:user_decision])
      redirect_to lsd_decisionmatchsituations_path+"/"+@lsd_decisionmatchsituation[0][:lsd_currentsituations_id].to_s+"/edit"
    else
      @user_login = session[:user_login]
      @decision_name = session[:user_decisionName]
      @decisionId = session[:user_decision]

      #create new instance
      @lsd_decisionmatchsituation = LsdDecisionmatchsituation.new
      @lsd_alternatives = LsdDecisionalternative.list_all(@decisionId)

      @actualSituation = @lsd_situations[@count][:id]
      @actualSituation_name = @lsd_situations[@count][:cs_currentsituation]
      @actualSituation_importance = @lsd_situations[@count][:cs_importancelevel]

      @simonBubbleSays = "I will give more points to the alternatives that fit best with what is going on in your life today."
      @jQuery = "new_lsd_decisionmatchsituation"

      #verify if life profile has data for using the life match tool
      @hidden_tools = Hash.new
      LsdDecision.hide_tools(@decisionId, @hidden_tools)

      @back_url = @count==0 ? new_lsd_decisionmatchgoal_path :  edit_lsd_decisionmatchsituation_path(@lsd_situations[@count-1][:id])
      respond_to do |format|
        format.html # new.html.erb
      end
    end
  end

  # GET /lsd_decisionmatchsituations/1/edit
  def edit
    @user_login = session[:user_login]
    @decision_name = session[:user_decisionName]
    @decisionId = session[:user_decision]

    @lsd_situations = LsdCurrentsituation.list_all(session[:user_id])
    @lsd_alternatives = LsdDecisionalternative.list_all(@decisionId)

    @actualSituation = params[:id]
    @SituationInfo = LsdCurrentsituation.find(@actualSituation)
    @actualSituation_name = @SituationInfo.cs_currentsituation
    @actualSituation_importance = @SituationInfo.cs_importancelevel

    @situations = @lsd_situations[0][:id].to_s
    @count = 1
    @previousGoal = 0
    for i in 1 .. @lsd_situations.size-1 do
        @situations = @situations + "|" + @lsd_situations[i][:id].to_s
        if(@actualSituation.to_s == @lsd_situations[i][:id].to_s)
          @count = i+1
          @previousGoal = @lsd_situations[i-1][:id]
        end
    end

    #split alternatives match
    @matchAlternatives_list = LsdDecisionmatchsituation.getMatch(@actualSituation, @decisionId)
    @matchAlternatives = (@matchAlternatives_list=="")? []:@matchAlternatives_list.split(":")

    @simonBubbleSays = "I will give more points to the alternatives that fit best with what is going on in your life today."
    @jQuery = "edit_lsd_decisionmatchsituation_"+@actualSituation.to_s

    #verify if life profile has data for using the life match tool
    @hidden_tools = Hash.new
    LsdDecision.hide_tools(@decisionId, @hidden_tools)

  end

  # POST /lsd_decisionmatchsituations
  def create
    @temp = params[:lsd_decisionmatchsituation][:dms_alternativesmatch] || []
    @situationtotal = LsdCurrentsituation.count_records(session[:user_id])

    params[:lsd_decisionmatchsituation][:lsd_decisions_id] = session[:user_decision]
    params[:lsd_decisionmatchsituation][:dms_alternativesmatch] = @temp.join(":") unless @temp.empty?

    @lsd_decisionmatchsituation = LsdDecisionmatchsituation.new(lsd_decisionmatchsituation_params)
    @lsd_decisionmatchsituation.dms_alternativesmatch = "0" if @lsd_decisionmatchsituation.dms_alternativesmatch.blank?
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
    if (params[:lsd_decisionmatchsituation][:dms_alternativesmatch][0]=="")
      params[:lsd_decisionmatchsituation][:dms_alternativesmatch].delete_at(0)
    end

    @temp =  (params[:lsd_decisionmatchsituation][:dms_alternativesmatch].size > 0) ? params[:lsd_decisionmatchsituation][:dms_alternativesmatch] : []
    @situationstotal = LsdCurrentsituation.count_records(session[:user_id])
    @old_alternatives = params[:matchalternatives]=="" ? [] : params[:matchalternatives].split(":")

    params[:lsd_decisionmatchsituation][:dms_alternativesmatch] = (params[:lsd_decisionmatchsituation][:dms_alternativesmatch].size > 0) ? params[:lsd_decisionmatchsituation][:dms_alternativesmatch].join(":") : ""

    respond_to do |format|
      if LsdDecisionmatchsituation.updateSituationMatch(params[:lsd_decisionmatchsituation][:dms_alternativesmatch], params[:id], session[:user_decision])
        #for each alternative update alternative total
        @total = @situationstotal.to_i-(params[:cs_importance].to_i-1)

        for alternative in @temp do
          if(@old_alternatives.include?("#{alternative}"))
            @old_alternatives.delete("#{alternative}")
          else
            LsdDecisionlifematch.updateAlternativeSituationTotal(alternative, @total)
          end
        end #end for alternative

        #remove the total from alternatives un-matched
        for alternative in @old_alternatives do
          LsdDecisionlifematch.updateAlternativeSituationTotal_set(alternative, @total)
        end

        if(params[:comeback].to_s == "1")
          LsdDecision.update_comeback("'lsd_decisionmatchgoals'", session[:user_decision])
          format.html { redirect_to lsd_decisions_path }
        else
          @situationsArray = params[:situations].split("|")  #come by id|id|id
          @situation_index = @situationsArray.index(params[:id])
          if(@situationsArray.size-1 == @situation_index)
            if(LsdDecisionmatchpersonality.existrecord(session[:user_decision])>0)
              format.html { redirect_to lsd_decisionmatchpersonalities_path+"/"+session[:user_decision].to_s+"/edit"  }
            else
              format.html { redirect_to new_lsd_decisionmatchpersonality_path  }
            end
          else
            if(LsdDecisionmatchsituation.count_records(session[:user_decision]) < @situationstotal)
              format.html { redirect_to new_lsd_decisionmatchsituation_path  }
            else
              format.html { redirect_to lsd_decisionmatchsituations_path+"/"+@situationsArray[@situation_index+1].to_s+"/edit"  }
            end
          end
        end #end save and comeback
      else
        format.html { redirect_to lsd_decisionmatchsituations_path+"/"+params[:id].to_s+"/edit" }

        #format.html { render :action => "edit" }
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
    params.require(:lsd_decisionmatchsituation).permit(:dms_alternativesmatch, :lsd_decisions_id, :lsd_currentsituations_id)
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
        format.html { redirect_to new_lsd_decisionmatchpersonality_path }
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
