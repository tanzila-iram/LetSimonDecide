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
    @lsd_decisionInfo = LsdDecision.getForActionPlan(session[:user_decision])    
    @decision_name = session[:user_decisionName]

    @bestalternative = @lsd_decisionInfo.d_bestoption == -1 ? "<span class=\"bold\">#{I18n.t('section.My_Decisions.txt_upps_tie')}</span>" : @lsd_decisionInfo.da_name
    
    # date print format
    temp = @lsd_decisionInfo.d_creationdate.to_fs(:db).split(" ")
    temp2 = temp[0].split("-")
    monthtemp = I18n.t('date.month_names')
    
    if session[:locale].to_s == "en-US"
      dateday = case temp2[2].to_s
                when "01" then "st"
                when "02" then "nd"
                when "03" then "rd"
                else "th"
                end  
      @decisionCreateDate = "#{monthtemp[temp2[1].to_i]} #{temp2[2]}#{dateday} - #{temp2[0]}"
    else
      @decisionCreateDate = "#{monthtemp[temp2[1].to_i]} #{temp2[2]} - #{temp2[0]}"
    end
    
    @user_login = session[:user_login]
    @user_public_name = session[:user_publicname]
    @decisionName = session[:user_decisionName]
    @simonBubbleSays = "You can talk the talk, but can you walk the walk? Creating an action plan helps you turn from a thinker into a go-getter-you’ve done enough thinking, so go get ‘em!"
    @locale = session[:locale]
    @jQuery = "new_lsd_decisionactionplan"
  
    respond_to do |format|
      format.html
      format.xml { render xml: @lsd_decisionactionplans }
    end
  end

  # GET /lsd_decisionactionplans/1/edit
  def edit
    # Ensure we fetch the action plan correctly
    @lsd_decisionactionplan = LsdDecisionactionplan.find_by(lsd_decisions_id: session[:user_decision])
  
    if @lsd_decisionactionplan.nil?
      flash[:error] = "Action plan not found for decision ID: #{session[:user_decision]}"
      redirect_to new_lsd_decisionactionplan_path and return
    end
  
    @lsd_decision_info = LsdDecision.getForActionPlan(session[:user_decision])
  
    if @lsd_decision_info.nil?
      flash[:error] = "Decision information not found for ID: #{session[:user_decision]}"
      redirect_to new_lsd_decisionactionplan_path and return
    end
  
    # Fix: Fetch action plan by actual `id`, not `lsd_decisions_id`
    @lsd_decisionactionplans = LsdDecisionactionplan.find_by(id: params[:id])
    @simonBubbleSays = "You can talk the talk, but can you walk the walk? Creating an action plan helps you turn from a thinker into a go-getter-you’ve done enough thinking, so go get ‘em!"

    if @lsd_decisionactionplans.nil?
      flash[:error] = "No action plan found with ID: #{params[:id]}"
    end
  
  
    @best_alternative = if @lsd_decision_info.d_bestoption == -1
      "<span class=\"bold\">#{t('section.My_Decisions.txt_upps_tie')}</span>"
    else
      @lsd_decision_info.d_name
    end
  
    # date print format
    temp = @lsd_decision_info.d_creationdate.to_fs(:db).split(" ")
    temp2 = temp[0].split("-")
    monthtemp = I18n.t('date.month_names')

    if session[:locale].to_s == "en-US"
      dateday = case temp2[2].to_s
                when "01" then "st"
                when "02" then "nd"
                when "03" then "rd"
                else "th"
                end  
      @decisionCreateDate = "#{monthtemp[temp2[1].to_i]} #{temp2[2]}#{dateday} - #{temp2[0]}"
    else
      @decisionCreateDate = "#{monthtemp[temp2[1].to_i]} #{temp2[2]} - #{temp2[0]}"
    end  
    deserialize_action_plan_attributes(@lsd_decisionactionplan)
    set_user_session_info
  
    @send_email_ok = flash[:emailok].nil? ? 0 : 1
    @jQuery = "edit_lsd_decisionactionplan_#{@lsd_decisionactionplan.id}"
  end
  

  # POST /lsd_decisionactionplans
  def create
    @lsd_decisionactionplan = LsdDecisionactionplan.new(lsd_decisionactionplan_params)
    @lsd_decisionactionplan.lsd_decisions_id = session[:user_decision]
    @lsd_decisionInfo = LsdDecision.find_by(id: session[:user_decision])
    
    what_arr, when_arr, who_arr, status_arr = {}, {}, {}, {}
    LsdDecisionactionplan.doHash(params, what_arr, when_arr, who_arr, status_arr, 0)
    
    # Check if any of the action plan arrays are empty
    if what_arr.empty? || what_arr.values.any?(&:blank?)
      flash[:alert] = "Please answer all fields in the action plan."
      redirect_to new_lsd_decisionactionplan_path and return
    elsif when_arr.empty? || when_arr.values.any?(&:blank?)
      flash[:alert] = "Please answer all fields in the action plan."
      redirect_to new_lsd_decisionactionplan_path and return
    elsif who_arr.empty? || who_arr.values.any?(&:blank?)
      flash[:alert] = "Please answer all fields in the action plan."
      redirect_to new_lsd_decisionactionplan_path and return
    elsif status_arr.empty? || status_arr.values.any?(&:blank?)
      flash[:alert] = "Please answer all fields in the action plan."
      redirect_to new_lsd_decisionactionplan_path and return
    end
    
    @lsd_decisionactionplan.assign_attributes(
      ap_what: Marshal.dump(what_arr),
      ap_when: Marshal.dump(when_arr),
      ap_who: Marshal.dump(who_arr),
      ap_status: Marshal.dump(status_arr)
    )
    
    respond_to do |format|
      if @lsd_decisionactionplan.save
        LsdDecision.updateActionPlan(session[:user_decision])
        format.html { redirect_to edit_lsd_decisionactionplan_path(session[:user_decision]) }
      else
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  # PUT /lsd_decisionactionplans/1
  def update
    what_arr = {}
    when_arr = {}
    who_arr = {}
    status_arr = {}
  
    # Process the form data
    LsdDecisionactionplan.doHash(params, what_arr, when_arr, who_arr, status_arr, 1)
  
    @lsd_decisionactionplans = LsdDecisionactionplan.find(params[:id])
  
    # Debugging: Check the data before saving
    puts "What Hash: #{what_arr.inspect}"
    puts "Who Hash: #{who_arr.inspect}"
    puts "When Hash: #{when_arr.inspect}"
    puts "Status Hash: #{status_arr.inspect}"
  
    # Ensure first value exists before saving
    if what_arr.empty? || what_arr["w_0"].blank?
      puts "❌ ERROR: First record (what1) is missing!"
    else
      puts "✅ First record (what1) found: #{what_arr['w_0']}"
    end
  
    # Save serialized data
    @lsd_decisionactionplans.ap_what = Marshal.dump(what_arr)
    @lsd_decisionactionplans.ap_when = Marshal.dump(when_arr)
    @lsd_decisionactionplans.ap_who = Marshal.dump(who_arr)
    @lsd_decisionactionplans.ap_status = Marshal.dump(status_arr)
  
    respond_to do |format|
      if @lsd_decisionactionplans.save!
        if params[:comeback].to_s == "1"
          format.html { redirect_to edit_lsd_decisionactionplan_path(session[:user_decision]) }
        else
          format.html { redirect_to lsd_decisions_path }
        end
      else
        format.html { render :edit }
        format.xml  { render :xml => @lsd_decisionactionplans.errors, status: :unprocessable_entity }
      end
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

    LsdDecisionactionplan.doHash(params, what_arr, when_arr, who_arr, status_arr, params[:form_type])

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
