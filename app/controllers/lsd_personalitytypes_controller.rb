class LsdPersonalitytypesController < ApplicationController
  before_action :verify_user
  
  # GET /lsd_personalitytypes  
  def index
    redirect_to "/"
  end
  
  # GET /lsd_personalitytypes/new/helplist
  def helplist
    @lsd_personalitytype = LsdPersonalitytype.new
    @user_login = session[:user_login]
    @locale = session[:locale]
    
    @simonBubbleSays = "personality_type_test"
    
    respond_to do |format|
      format.html # helplist.html.erb
    end
  end
  # GET /lsd_personalitytypes/new/tiebreak
  def tiebreak
    @lsd_personalitytype = LsdPersonalitytype.find_by_lsd_users_id(session[:user_id])
    @tie = @lsd_personalitytype.pt_tieparams
    @user_login = session[:user_login]
    @locale = session[:locale]
    
    @temp = @tie.split("&")
    
    if(@temp[0] == 'alternative')
      @define = 1 #needs to define only alternative type
      @type1 = @lsd_personalitytype.pt_dominanttype      
      @temp2 = @temp[1].split("-")  #temporal mientas el JS esta listo
      @type2 = @temp2[0]
      @options = "dominant type:"+@type1.to_s+" -- alternative tie:"+@temp[1]
    else #tie=dominant      
      @define = 2 #needs to define both alternative and dominant type
      @temp2 = @temp[1].split("-")  #temporal mientas el JS esta listo
      @type1 = @temp2[0]
      @type2 = @temp2[1]
      @options = "dominant tie:"+@temp[1]
    end 
    
    @simonBubbleSays = "personality_type_tie"
    
    respond_to do |format|
      format.html
    end
  end

  def show        
    @lsd_personalitytype = LsdPersonalitytype.find_by_lsd_users_id(session[:user_id])
    @user_login = session[:user_login]
    @locale = session[:locale]

    #urls for back and next navegation 
    if( LsdFavoriteactivity.count_records(session[:user_id]) > 0 )
      @next_url = lsd_lifeprofiles_path+"/show"
    else 
      @next_url = new_lsd_favoriteactivity_path
    end    
    @back_url = edit_lsd_personalitytype_path(session[:user_id])

    @typedetails = {}
    @typedetails["chk_monkey"] = ["hlp_monkey_imaginative", "hlp_monkey_creative", "hlp_monkey_crafter", "hlp_monkey_performer", "hlp_monkey_composer", "hlp_monkey_independent", "hlp_monkey_inventive", "hlp_monkey_intuitive", "hlp_monkey_inspired", "hlp_monkey_productive"]
    @typedetails["chk_squirrel"] = ["hlp_squirrel_careful", "hlp_squirrel_controlled", "hlp_squirrel_conscientious", "hlp_squirrel_disciplined", "hlp_squirrel_pragmatic", "hlp_squirrel_orderly", "hlp_squirrel_cautious", "hlp_squirrel_structured", "hlp_squirrel_reliable", "hlp_squirrel_perfectionist"]
    @typedetails["chk_elephant"] = ["hlp_elephant_analytical", "hlp_elephant_methodical", "hlp_elephant_practical", "hlp_elephant_scientific", "hlp_elephant_inventor", "hlp_elephant_critical_thinker", "hlp_elephant_rational", "hlp_elephant_logical", "hlp_elephant_calculating", "hlp_elephant_consistent"]
    @typedetails["chk_lion"] = ["hlp_lion_gregarious", "hlp_lion_impulsive", "hlp_lion_competitive", "hlp_lion_assertive", "hlp_lion_shrewd", "hlp_lion_outgoing", "hlp_lion_ambitious", "hlp_lion_sociable", "hlp_lion_communicative", "hlp_lion_dominant"]
    @typedetails["chk_bear"] = ["hlp_bear_respectful", "hlp_bear_selfdirected", "hlp_bear_private", "hlp_bear_stoic", "hlp_bear_solitary", "hlp_bear_thoughtful", "hlp_bear_dependable", "hlp_bear_cooperative", "hlp_bear_solicitous", "hlp_bear_conventional"]
    @typedetails["chk_giraffe"] = ["hlp_giraffe_pleasure_seeking", "hlp_giraffe_flexible", "hlp_giraffe_adventurous", "hlp_giraffe_nonconforming", "hlp_giraffe_friendly", "hlp_giraffe_impetuous", "hlp_giraffe_impulsive", "hlp_giraffe_casual", "hlp_giraffe_unconcerned", "hlp_giraffe_relaxed"]
    
    @simonBubbleSays = "personality_type_show"
    
    respond_to do |format|
      format.html # show.html.erb
    end
  end

  # GET /lsd_personalitytypes/new
  # GET /lsd_personalitytypes/new.xml
  def new
    @personality = LsdPersonalitytype.find_by(lsd_users_id: session[:user_id])

    if @personality.present?
      if @personality.pt_tieparams != "foo"
        redirect_to "#{lsd_personalitytypes_path}/new/tiebreak"
      else
        redirect_to lsd_personalitytypes_path + "/show"
      end
    else
      @lsd_personalitytype = LsdPersonalitytype.new
      @user_login = session[:user_login]
      @locale = session[:locale]
      
      @simonBubbleSays = "personality_type"
      respond_to(&:html)
    end
  end

  # GET /lsd_personalitytypes/1/edit
  def edit
    @lsd_personalitytype = LsdPersonalitytype.find_by_lsd_users_id(session[:user_id])
    @user_login = session[:user_login]
    @locale = session[:locale]
      
    @simonBubbleSays = "personality_type"
    
  end

  # POST /lsd_personalitytypes
  def create
    personality_type_params = lsd_personalitytype_params
    personality_type_params[:lsd_users_id] = session[:user_id]
  
    if params[:fromhelp].nil?
      # Normal form submission
      personality_type_params[:pt_tieparams] = "foo"
      
      # Check if primary or secondary type is empty
      if personality_type_params[:pt_dominanttype].blank? || personality_type_params[:pt_alternativetype].blank?
        @lsd_personalitytype = LsdPersonalitytype.new(personality_type_params) # Initialize new object
        respond_to do |format|
          format.html { 
            flash[:alert] = "Please select both primary and secondary personality types"
            render action: "new" 
          }
        end
        return
      end
      
      @lsd_personalitytype = LsdPersonalitytype.new(personality_type_params)
      
      respond_to do |format|
        if @lsd_personalitytype.save
          # Check for comeback and commit type
          if params[:comeback] == "0" && params[:commit] == "Save"
            format.html { redirect_to '/lsd_lifeprofiles/show' }
          elsif params[:comeback] == "1" && params[:next]
            format.html { redirect_to "#{lsd_personalitytypes_path}/show" }
          else
            # Default redirect
            format.html { redirect_to @lsd_personalitytype }
          end
        else
          format.html { render action: "new" }
        end
      end  
    else
      # Help list submission
      hash = {
        'chk_monkey' => params[:opt1].nil? ? 0 : params[:opt1].length,
        'chk_squirrel' => params[:opt2].nil? ? 0 : params[:opt2].length,
        'chk_elephant' => params[:opt3].nil? ? 0 : params[:opt3].length,
        'chk_lion' => params[:opt4].nil? ? 0 : params[:opt4].length,
        'chk_bear' => params[:opt5].nil? ? 0 : params[:opt5].length,
        'chk_giraffe' => params[:opt6].nil? ? 0 : params[:opt6].length
      }
      
      hash2 = hash.sort_by { |_, v| -v }
      @dominant = hash2.select { |_, v| v >= hash2.first[1] }.map { |k, _| k }
      
      @lsd_personalitytype = LsdPersonalitytype.find_or_initialize_by(lsd_users_id: session[:user_id])
      
      if @dominant.length == 1
        hash2.reject! { |k, _| k == @dominant.first }
        @alternative = hash2.select { |_, v| v >= hash2.first[1] }.map { |k, _| k }
        
        if @alternative.length == 1
          update_params = {
            pt_dominanttype: @dominant.first,
            pt_alternativetype: @alternative.first,
            pt_tieparams: "foo"
          }
        else
          # FIX: This is where we need to properly set alternative tie
          update_params = {
            pt_dominanttype: @dominant.first,
            pt_tieparams: "alternative&" + @alternative.join("-"),
            pt_alternativetype: nil # Clear any existing alternative
          }
        end
      else
        update_params = {
          pt_tieparams: "dominant&" + @dominant.join("-"),
          pt_dominanttype: nil, # Clear until tie is resolved
          pt_alternativetype: nil
        }
      end
      
      if @lsd_personalitytype.update(update_params)
        if @lsd_personalitytype.pt_tieparams != "foo"
          redirect_to "#{lsd_personalitytypes_path}/new/tiebreak"
        else
          redirect_to "#{lsd_personalitytypes_path}/show"
        end
      else
        render action: "new"
      end
    end
  end


  def update
    @lsd_personalitytype = LsdPersonalitytype.find_by(lsd_users_id: session[:user_id])
    
    # Initialize update parameters
    update_params = lsd_personalitytype_params.to_h
    puts "Form params: #{update_params.inspect}"
    
    if params[:from_tiebreak] == "1"
      update_params[:pt_tieparams] = "foo" # Clear tie status
      
      # For alternative ties, ensure we have both types
      if params[:tie_type] == "alternative"
        # 1. First get dominant type (priority order):
        #    - From form params if submitted
        #    - From existing record
        #    - From tieparams if available
        update_params[:pt_dominanttype] ||= @lsd_personalitytype.pt_dominanttype
        if update_params[:pt_dominanttype].blank? && @lsd_personalitytype.pt_tieparams.start_with?('dominant&')
          update_params[:pt_dominanttype] = @lsd_personalitytype.pt_tieparams.split('&').last.split('-').first
        end
        
        # 2. Validate we have both types
        if update_params[:pt_alternativetype].blank?
          flash[:alert] = "Please select your secondary personality type"
          redirect_to "#{lsd_personalitytypes_path}/new/tiebreak"
          return
        end
      end
    end
  
    # Final validation
    if update_params[:pt_dominanttype].blank? || update_params[:pt_alternativetype].blank?
      flash[:alert] = "Please provide both Primary and Secondary Personality Types"
      return redirect_back(fallback_location: edit_lsd_personalitytype_path(@lsd_personalitytype))
    end
      
    if @lsd_personalitytype.update(update_params)
      flash[:notice] = "Personality type updated successfully."
      
      # Handle redirect based on comeback and button pressed
      if params[:comeback] == "0" && params[:commit] == "Save"
        redirect_to '/lsd_lifeprofiles/show'
      elsif params[:comeback] == "1" && params[:next]
        redirect_to "#{lsd_personalitytypes_path}/show"
      else
        # Default redirect if no specific conditions met
        redirect_to "#{lsd_personalitytypes_path}/show"
      end
    else
      flash[:alert] = "Failed to update personality type: #{@lsd_personalitytype.errors.full_messages.join(', ')}"
      render action: "edit"
    end
  end

  def destroy
    @lsd_personalitytype = LsdPersonalitytype.find(session[:user_id])
    @lsd_personalitytype.destroy

    respond_to do |format|
      format.html { redirect_to(lsd_personalitytypes_url) }
    end
  end

  private
 
  # Strong Parameters
  def lsd_personalitytype_params
    params.require(:lsd_personalitytype).permit(:pt_tieparams, :pt_dominanttype, :pt_alternativetype, :lsd_users_id)
  end
end
