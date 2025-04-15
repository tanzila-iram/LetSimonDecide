class LsdDecisionmatchactivitiesController < ApplicationController
  before_action :verify_user
  before_action :set_decision_data, only: [ :new, :edit, :create, :update ]

  # GET /lsd_decisionmatchactivities
  def index
    redirect_to root_path
  end

  # GET /lsd_decisionmatchactivities/1
  def show
    redirect_to root_path
  end

  # GET /lsd_decisionmatchactivities/new
  def new
    @lsd_alternatives = LsdDecisionalternative.list_all(session[:user_decision])
    if(LsdDecisionmatchactivity.existrecord(session[:user_decision],@lsd_alternatives[0][:id])==1)
      redirect_to edit_lsd_decisionmatchactivity_path(session[:user_decision])
    else
      @user_login = session[:user_login]
      @decision_name = session[:user_decisionName]
      @decisionId = session[:user_decision]

      @lsd_decisionmatchactivity = LsdDecisionmatchactivity.new
      @lsd_activities = LsdFavoriteactivity.list_all(session[:user_id])

      @simonBubbleSays = "To make sure I don't send a snow bunny to the desert or a city boy to the farm, I carefully compare your alternatives with all your hobbies and pastimes."
      @jQuery = "new_lsd_decisionmatchactivity"

      #verify if life profile has data for using the life match tool
      @hidden_tools = Hash.new
      LsdDecision.hide_tools(@decisionId, @hidden_tools)

      #verify next tool
      if(@hidden_tools["hide_pointofview"]==0) #point of view tool is selected
         @next_section = "Match_Points_of_View.title_match_factspoints"
      else
         @next_section = "Decision_Processing.title_goTo"
      end

      respond_to do |format|
        format.html # new.html.erb
        format.xml  { render :xml => @lsd_decisionmatchactivity }
      end
    end
  end

  # GET /lsd_decisionmatchactivities/1/edit
  def edit
    @user_login = session[:user_login]
    @decision_name = session[:user_decisionName]
    @decisionId = session[:user_decision]

    @lsd_decisionmatchactivity = LsdDecisionmatchactivity.list_all(params[:id])

    @lsd_activities = LsdFavoriteactivity.list_all(session[:user_id])
    @lsd_alternatives = LsdDecisionalternative.list_all(@decisionId)

    #for checkboxes
    @matchActivities = Hash.new
    for match in @lsd_decisionmatchactivity do
      @matchActivities[match.lsd_decisionalternatives_id]  = match.dma_activities
    end

    @simonBubbleSays = "To make sure I don't send a snow bunny to the desert or a city boy to the farm, I carefully compare your alternatives with all your hobbies and pastimes."
    @jQuery = "edit_lsd_decisionmatchactivity_#{session[:user_decision]}"

    #verify if life profile has data for using the life match tool
    @hidden_tools = Hash.new
    LsdDecision.hide_tools(@decisionId, @hidden_tools)

  end

  # POST /lsd_decisionmatchactivities
  def create
    @temp = params[:alternatives].split(":")
    @tempActivities = params[:activities].split(":")
    i = 1
    params[:lsd_decisionmatchactivity][:lsd_decisions_id] = session[:user_decision]
    for alternative in @temp do
      total = 0
      params[:lsd_decisionmatchactivity][:lsd_decisionalternatives_id] = alternative
      value = @tempActivities.size
      for activity in @tempActivities do
        if( !params[:"#{alternative}"].nil? && params[:"#{alternative}"].include?(activity) )
          total = total + value
        end
        value = value - 1
      end #end for activity for calculate total
      params[:lsd_decisionmatchactivity][:dma_activities] = params[:"#{alternative}"].nil? ? "" : params[:"#{alternative}"].join(":")
      # @lsd_decisionmatchactivity = LsdDecisionmatchactivity.find_or_create_by(decisionmatchactivity_params)
      # Define lookup keys
      lookup_keys = {
        lsd_decisions_id: decisionmatchactivity_params[:lsd_decisions_id],
        lsd_decisionalternatives_id: decisionmatchactivity_params[:lsd_decisionalternatives_id]
      }

      # Find existing record or initialize a new one
      @lsd_decisionmatchactivity = LsdDecisionmatchactivity.find_or_initialize_by(lookup_keys)

      # Update attributes (whether it's a new record or existing)
      @lsd_decisionmatchactivity.assign_attributes(decisionmatchactivity_params)

      if(@lsd_decisionmatchactivity.save)
        LsdDecisionlifematch.updateAlternativeActivityTotal(alternative, total)

        session[:user_decisionNavigation][9]=1
        LsdDecision.updateSectionCreated(session[:user_decisionNavigation], session[:user_decision])
      else
        i = 0
      end #end if save
    end #end for alternative

    respond_to do |format|
      if i == 1
        if(session[:user_decisionNewTools][1]==1)
           session[:user_decisionNewTools][1]=0
           LsdDecision.updateDecisionNewTools(session[:user_decisionNewTools], session[:user_decision])
        end
        if(params[:comeback].to_s == "1")
            LsdDecision.update_comeback("'lsd_decisionmatchactivities'", session[:user_decision])
            format.html { redirect_to lsd_decisions_path }
        else
            #verify if life profile has data for using the life match tool
            @hidden_tools = Hash.new
            LsdDecision.hide_tools(session[:user_decision], @hidden_tools)
            if(@hidden_tools["hide_pointofview"]==0) #point of view tool is selected
               if(LsdDecisionpointofview.count_records(session[:user_decision])>0)
                   format.html { redirect_to edit_lsd_decisionpointofview_path(session[:user_decision]) }
               else
                   format.html { redirect_to new_lsd_decisionpointofview_path }
               end
            else # redirect to process complete page
              #The factor score is not completed and it is blocked
              if(session[:factorflag]==1)
                format.html { redirect_to new_lsd_decisionscorefactor_path }
              else
                format.html { redirect_to lsd_decisions_path+"/show/simonsays" }
              end
            end #point of view is not a selected tool
        end #end if save and comeback
      else
        format.html { redirect_to new_lsd_decisionmatchactivity_path }
      end
    end
  end

  # PUT /lsd_decisionmatchactivities/1
  def update
    @temp = params[:alternatives].split(":")
     @tempActivities = params[:activities].split(":")
     for alternative in @temp do
       total = 0
       value = @tempActivities.size
       for activity in @tempActivities do
         if( !params[:"#{alternative}"].nil? && params[:"#{alternative}"].include?(activity) )
           total = total + value
         end
         value = value - 1
       end #end for activity for calcula total
       @temp = params[:"#{alternative}"].nil? ? "" : params[:"#{alternative}"].join(":")
       LsdDecisionmatchactivity.updateActivitiesMatch(@temp, alternative)

       if(LsdDecisionmatchactivity.existrecord(session[:user_decision],alternative) == 0)
         params[:lsd_decisionmatchactivity][:lsd_decisions_id] = session[:user_decision]
         params[:lsd_decisionmatchactivity][:lsd_decisionalternatives_id] = alternative
         params[:lsd_decisionmatchactivity][:dma_activities] = @temp
         @lsd_decisionmatchactivity = LsdDecisionmatchactivity.new(params[:lsd_decisionmatchactivity])
         @lsd_decisionmatchactivity.save
       end

       LsdDecisionlifematch.updateAlternativeActivityTotal(alternative, total)
     end #end for alternative

     if(params[:comeback].to_s == "1")
       LsdDecision.update_comeback("'lsd_decisionmatchactivities'", session[:user_decision])
       redirect_to lsd_decisions_path
     else
       #verify if life profile has data for using the life match tool
      @hidden_tools = Hash.new
       LsdDecision.hide_tools(session[:user_decision], @hidden_tools)
       if(@hidden_tools["hide_pointofview"]==0) #point of view tool is selected
         if(LsdDecisionpointofview.count_records(session[:user_decision])>0)
           redirect_to edit_lsd_decisionpointofview_path(session[:user_decision])
         else
           redirect_to lsd_decisionpointofviews_path+"/new"
         end
       else # redirect to process complete page
         #The factor score is not completed and it is blocked
         if(session[:factorflag]==1)
           redirect_to new_lsd_decisionscorefactor_path
         else
           redirect_to lsd_decisions_path+"/show/simonsays"
         end
       end #point of view is not a selected tool
     end #end if save and comeback

   end

  # DELETE /lsd_decisionmatchactivities/1
  def destroy
    @lsd_decisionmatchactivity = LsdDecisionmatchactivity.find(params[:id])
    @lsd_decisionmatchactivity.destroy

    respond_to do |format|
      format.html { redirect_to lsd_decisionmatchactivities_url }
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

  def set_decision_data
    @user_login = session[:user_login]
    @decisionName = session[:user_decisionName]
    @decisionId = session[:user_decision]
    @lsd_alternatives = LsdDecisionalternative.list_all(@decisionId)
  end

  def decisionmatchactivity_params
    params.require(:lsd_decisionmatchactivity).permit(:lsd_decisions_id, :lsd_decisionalternatives_id, :dma_activities)
  end

  def update_decision_tools_and_redirect
    if session[:user_decisionNewTools][1] == 1
      session[:user_decisionNewTools][1] = 0
      LsdDecision.updateDecisionNewTools(session[:user_decisionNewTools], session[:user_decision])
    end

    @hidden_tools = LsdDecision.hide_tools(session[:user_decision])
    if @hidden_tools["hide_pointofview"] == 0
      redirect_to LsdDecisionpointofview.count_records(session[:user_decision]) > 0 ?
        edit_lsd_decisionpointofview_path(session[:user_decision]) :
        new_lsd_decisionpointofview_path
    else
      session[:factorflag] == 1 ?
        redirect_to(new_lsd_decisionscorefactor_path) :
        redirect_to("#{lsd_decisions_path}/show/simonsays")
    end
  end
end
