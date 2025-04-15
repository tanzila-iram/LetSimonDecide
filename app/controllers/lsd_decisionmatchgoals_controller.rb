class LsdDecisionmatchgoalsController < ApplicationController
  before_action :verify_user
  # before_action :set_lsd_decisionmatchgoal, only: [ :edit, :update, :destroy ]
  # before_action :set_user_goals_and_decision, only: [ :new, :edit ]

  # GET /lsd_decisionmatchgoals
  def index
    redirect_to root_path
  end

  # GET /lsd_decisionmatchgoals/1
  def show
    redirect_to root_path
  end

  # GET /lsd_decisionmatchgoals/new
  def new

    @lsd_usergoals = LsdGoal.list_all(session[:user_id])
    @count = LsdDecisionmatchgoal.count_records(session[:user_decision])
    if(@lsd_usergoals.size == @count) #all goals was matched
      @lsd_decisionmatchgoal = LsdDecisionmatchgoal.list_all(session[:user_decision])
      redirect_to lsd_decisionmatchgoals_path+"/"+@lsd_decisionmatchgoal[0][:lsd_goals_id].to_s+"/edit"
    else
      @user_login = session[:user_login]
      @decision_name = session[:user_decisionName]
      @decisionId = session[:user_decision]

      #new instance creation
      @lsd_decisionmatchgoal = LsdDecisionmatchgoal.new
      @lsd_alternatives = LsdDecisionalternative.list_all(@decisionId)

      @actualGoal = @lsd_usergoals[@count][:id]
      @actualGoal_name = @lsd_usergoals[@count][:g_goals]
      @actualGoal_importance = @lsd_usergoals[@count][:g_importance]

      @simonBubbleSays = "Checking your alternatives against your goals is a must. In my analysis, I will give points not only to the alternatives you choose but also to the ones that bring you closer to your goals."
      @jQuery = "new_lsd_decisionmatchgoal"

      #verify if life profile has data for using the life match tool
      @hidden_tools = Hash.new
      LsdDecision.hide_tools(@decisionId, @hidden_tools)


      @back_url = @count==0 ? (@hidden_tools["hide_scores"]==0)? new_lsd_decisionscorefactor_path : new_lsd_decisionalternative_path :  edit_lsd_decisionmatchgoal_path(@lsd_usergoals[@count-1][:id])

      respond_to do |format|
        format.html # new.html.erb
      end

    end
  end

  # GET /lsd_decisionmatchgoals/1/edit
  def edit
    @user_login = session[:user_login]
    @decision_name = session[:user_decisionName]
    @decisionId = session[:user_decision]

    @lsd_goals = LsdGoal.list_all(session[:user_id])
    @lsd_alternatives = LsdDecisionalternative.list_all(@decisionId)

    @actualGoal = params[:id]
    @goalInfo = LsdGoal.find(@actualGoal)
    @actualGoal_name = @goalInfo.g_goals
    @actualGoal_importance = @goalInfo.g_importance

    @goals = @lsd_goals[0][:id].to_s
    @count = 1
    @previousGoal = 0
    for i in 1 .. @lsd_goals.size-1 do
        @goals = @goals + "|" + @lsd_goals[i][:id].to_s
        if(@actualGoal.to_s == @lsd_goals[i][:id].to_s)
          @count = i+1
          @previousGoal = @lsd_goals[i-1][:id]
        end
    end

    #split alternatives match
    @matchAlternatives_list = LsdDecisionmatchgoal.getMatch(@actualGoal, @decisionId)
    @matchAlternatives = @matchAlternatives_list.split(":")

    @simonBubbleSays = "Checking your alternatives against your goals is a must. In my analysis, I will give points not only to the alternatives you choose but also to the ones that bring you closer to your goals."
    @jQuery = "edit_lsd_decisionmatchgoal_"+@actualGoal.to_s

    #verify if life profile has data for using the life match tool
    @hidden_tools = Hash.new
    LsdDecision.hide_tools(@decisionId, @hidden_tools)

  end

  # POST /lsd_decisionmatchgoals
  def create
    @temp = params[:lsd_decisionmatchgoal][:dmg_alternativesmatch].nil? ? [] : params[:lsd_decisionmatchgoal][:dmg_alternativesmatch]
    @goalstotal = LsdGoal.count_records(session[:user_id])

    params[:lsd_decisionmatchgoal][:lsd_decisions_id] = session[:user_decision]
    params[:lsd_decisionmatchgoal][:dmg_alternativesmatch] = (params[:lsd_decisionmatchgoal][:dmg_alternativesmatch].nil?) ? 0 : params[:lsd_decisionmatchgoal][:dmg_alternativesmatch].join(":")
    @lsd_decisionmatchgoal = LsdDecisionmatchgoal.new(lsd_decisionmatchgoals_params)

    respond_to do |format|
      if @lsd_decisionmatchgoal.save
        for alternative in @temp do
          LsdDecisionlifematch.updateAlternativeGoalTotal(alternative, @goalstotal.to_i-(params[:g_importance].to_i-1))
        end
        session[:user_decisionNavigation][6]=1
        LsdDecision.updateSectionCreated(session[:user_decisionNavigation], session[:user_decision])

        if(params[:comeback].to_s == "1")
           LsdDecision.update_comeback("'lsd_decisionmatchgoals'", session[:user_decision])
           format.html { redirect_to lsd_decisions_path }
        else
          if(LsdDecisionmatchgoal.count_records(session[:user_decision]) == @goalstotal)
            #goto match currentsituation
            format.html { redirect_to lsd_decisionmatchsituations_path + "/new"  }
          else
            format.html { redirect_to lsd_decisionmatchgoals_path + "/new" }
          end
        end # end save and comeback
      else
        format.html { render :action => "new" }
      end
    end
  end

  # PUT /lsd_decisionmatchgoals/1
  def update
    if (params[:lsd_decisionmatchgoal][:dmg_alternativesmatch][0]=="")
      params[:lsd_decisionmatchgoal][:dmg_alternativesmatch].delete_at(0)
    end

    @temp = (params[:lsd_decisionmatchgoal][:dmg_alternativesmatch].size > 0) ? params[:lsd_decisionmatchgoal][:dmg_alternativesmatch] : []
    @goalstotal = LsdGoal.count_records(session[:user_id])
    @old_alternatives = params[:matchalternatives]=="" ? [] : params[:matchalternatives].split(":")

    params[:lsd_decisionmatchgoal][:dmg_alternativesmatch] = (params[:lsd_decisionmatchgoal][:dmg_alternativesmatch].size > 0) ? params[:lsd_decisionmatchgoal][:dmg_alternativesmatch].join(":") : ""

    respond_to do |format|
      #update Goalmatch record
      if LsdDecisionmatchgoal.updateGoalMatch(params[:lsd_decisionmatchgoal][:dmg_alternativesmatch], params[:id], session[:user_decision])
        #for each alternative update alternative total
        @total = @goalstotal.to_i-(params[:g_importance].to_i-1)
        for alternative in @temp do
          if(@old_alternatives.include?("#{alternative}"))
            @old_alternatives.delete("#{alternative}")
          else
            LsdDecisionlifematch.updateAlternativeGoalTotal(alternative, @total)
          end #end if
        end
        #remove the total from alternatives un-matched
        for alternative in @old_alternatives do
          LsdDecisionlifematch.updateAlternativeGoalTotal_set(alternative, @total)
        end

        if(params[:comeback].to_s == "1")
           LsdDecision.update_comeback("'lsd_decisionmatchgoals'", session[:user_decision])
           format.html { redirect_to lsd_decisions_path }
        else
            @goalsArray = params[:goals].split("|")  #come by id|id|id
            @goal_index = @goalsArray.index(params[:id])

            if(@goalsArray.size-1 == @goal_index)
              if(LsdDecisionmatchsituation.count_records(session[:user_decision])>0)
                @matchsituations = LsdDecisionmatchsituation.list_all(session[:user_decision])
                format.html { redirect_to lsd_decisionmatchsituations_path+"/"+@matchsituations[0][:lsd_currentsituations_id].to_s+"/edit"  }
              else
                format.html { redirect_to lsd_decisionmatchsituations_path+"/new"  }
              end
            else
              #check if matchgoals has all goals matched
              if(LsdDecisionmatchgoal.count_records(session[:user_decision]) < @goalstotal)
                format.html { redirect_to lsd_decisionmatchgoals_path+"/new"  }
              else
               format.html { redirect_to lsd_decisionmatchgoals_path+"/"+@goalsArray[@goal_index+1].to_s+"/edit"  }
              end
            end
        end #end save and comeback

      else
        format.html { render :action => "edit" }
      end
    end
  end

  # DELETE /lsd_decisionmatchgoals/1
  def destroy
    @lsd_decisionmatchgoal.destroy

    respond_to do |format|
      format.html { redirect_to lsd_decisionmatchgoals_url }
    end
  end

  private

  def set_lsd_decisionmatchgoal
    @lsd_decisionmatchgoal = LsdDecisionmatchgoal.find(params[:id])
  end

  def lsd_decisionmatchgoals_params
    params.require(:lsd_decisionmatchgoal).permit(:lsd_goals_id, :lsd_decisions_id, :dmg_alternativesmatch)
  end


  def set_user_goals_and_decision
    @lsd_usergoals = LsdGoal.list_all(session[:user_id])
    @count = LsdDecisionmatchgoal.count_records(session[:user_decision])
    @decision_id = session[:user_decision]
  end

  def handle_create_response(format)
    @temp = params[:lsd_decisionmatchgoal][:dmg_alternativesmatch].presence || []
    @goalstotal = LsdGoal.count_records(session[:user_id])

    @temp.each do |alternative|
      LsdDecisionlifematch.updateAlternativeGoalTotal(alternative, @goalstotal.to_i - (params[:g_importance].to_i - 1))
    end

    session[:user_decisionNavigation][6] = 1
    LsdDecision.updateSectionCreated(session[:user_decisionNavigation], session[:user_decision])

    if params[:comeback] == "1"
      LsdDecision.update_comeback("'lsd_decisionmatchgoals'", session[:user_decision])
      format.html { redirect_to lsd_decisions_path }
    else
      redirect_based_on_goal_count(format)
    end
  end

  def handle_update_response(format)
    @temp = params[:lsd_decisionmatchgoal][:dmg_alternativesmatch].presence || []
    @goalstotal = LsdGoal.count_records(session[:user_id])
    @old_alternatives = params[:matchalternatives].presence || []

    @total = @goalstotal.to_i - (params[:g_importance].to_i - 1)
    @temp.each do |alternative|
      update_alternatives_for_match(alternative)
    end

    @old_alternatives.each { |alternative| LsdDecisionlifematch.updateAlternativeGoalTotal_set(alternative, @total) }

    if params[:comeback] == "1"
      LsdDecision.update_comeback("'lsd_decisionmatchgoals'", session[:user_decision])
      format.html { redirect_to lsd_decisions_path }
    else
      redirect_based_on_goal_count(format)
    end
  end

  def update_alternatives_for_match(alternative)
    if @old_alternatives.include?(alternative)
      @old_alternatives.delete(alternative)
    else
      LsdDecisionlifematch.updateAlternativeGoalTotal(alternative, @total)
    end
  end

  def redirect_based_on_goal_count(format)
    if LsdDecisionmatchgoal.count_records(session[:user_decision]) == @goalstotal
      format.html { redirect_to new_lsd_decisionmatchsituations_path }
    else
      format.html { redirect_to new_lsd_decisionmatchgoals_path }
    end
  end
end
