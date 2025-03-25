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

    if @temp[0] == "alternative"
      @define = 1 # needs to define only alternative type
      @type1 = @lsd_personalitytype.pt_dominanttype
      @temp2 = @temp[1].split("-")  # temporal mientas el JS esta listo
      @type2 = @temp2[0]
      @options = "dominant type:"+@type1.to_s+" -- alternative tie:"+@temp[1]
    else # tie=dominant
      @define = 2 # needs to define both alternative and dominant type
      @temp2 = @temp[1].split("-")  # temporal mientas el JS esta listo
      @type1 = @temp2[0]
      @type2 = @temp2[1]
      @options = "dominant tie:"+@temp[1]
    end

    @simonBubbleSays = "personality_type_tie"

    respond_to do |format|
      format.html # tiebreak.html.erb
    end
  end

  # GET /lsd_personalitytypes/1
  # GET /lsd_personalitytypes/1.xml
  def show
    @lsd_personalitytype = LsdPersonalitytype.find_by_lsd_users_id(session[:user_id])
    @user_login = session[:user_login]
    @locale = session[:locale]

    # urls for back and next navegation
    if LsdFavoriteactivity.count_records(session[:user_id]) > 0
      @next_url = lsd_lifeprofiles_path+"/show"
    else
      @next_url = new_lsd_favoriteactivity_path
    end
    @back_url = edit_lsd_personalitytype_path(session[:user_id])

    @typedetails = {}
    @typedetails["chk_monkey"] = [ "hlp_monkey_imaginative", "hlp_monkey_creative", "hlp_monkey_crafter", "hlp_monkey_performer", "hlp_monkey_composer", "hlp_monkey_independent", "hlp_monkey_inventive", "hlp_monkey_intuitive", "hlp_monkey_inspired", "hlp_monkey_productive" ]
    @typedetails["chk_squirrel"] = [ "hlp_squirrel_careful", "hlp_squirrel_controlled", "hlp_squirrel_conscientious", "hlp_squirrel_disciplined", "hlp_squirrel_pragmatic", "hlp_squirrel_orderly", "hlp_squirrel_cautious", "hlp_squirrel_structured", "hlp_squirrel_reliable", "hlp_squirrel_perfectionist" ]
    @typedetails["chk_elephant"] = [ "hlp_elephant_analytical", "hlp_elephant_methodical", "hlp_elephant_practical", "hlp_elephant_scientific", "hlp_elephant_inventor", "hlp_elephant_critical_thinker", "hlp_elephant_rational", "hlp_elephant_logical", "hlp_elephant_calculating", "hlp_elephant_consistent" ]
    @typedetails["chk_lion"] = [ "hlp_lion_gregarious", "hlp_lion_impulsive", "hlp_lion_competitive", "hlp_lion_assertive", "hlp_lion_shrewd", "hlp_lion_outgoing", "hlp_lion_ambitious", "hlp_lion_sociable", "hlp_lion_communicative", "hlp_lion_dominant" ]
    @typedetails["chk_bear"] = [ "hlp_bear_respectful", "hlp_bear_selfdirected", "hlp_bear_private", "hlp_bear_stoic", "hlp_bear_solitary", "hlp_bear_thoughtful", "hlp_bear_dependable", "hlp_bear_cooperative", "hlp_bear_solicitous", "hlp_bear_conventional" ]
    @typedetails["chk_giraffe"] = [ "hlp_giraffe_pleasure_seeking", "hlp_giraffe_flexible", "hlp_giraffe_adventurous", "hlp_giraffe_nonconforming", "hlp_giraffe_friendly", "hlp_giraffe_impetuous", "hlp_giraffe_impulsive", "hlp_giraffe_casual", "hlp_giraffe_unconcerned", "hlp_giraffe_relaxed" ]

    @simonBubbleSays = "personality_type_show"

    respond_to do |format|
      format.html # show.html.erb
    end
  end

  # GET /lsd_personalitytypes/new
  def new
    @personality = LsdPersonalitytype.find_by(lsd_users_id: session[:user_id])

    if @personality.present?
      if @personality.pt_tieparams != "foo"
        redirect_to "#{lsd_personalitytypes_path}/new/tiebreak"
      else
        redirect_to "#{lsd_personalitytypes_path}/show"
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
    # Assign user ID to params
    lsd_params = lsd_personalitytype_params.merge(lsd_users_id: session[:user_id])
    puts "DEBUG: Params received - #{lsd_params.inspect}"

    if params[:fromhelp].nil? # Comes from initial form
      lsd_params[:pt_tieparams] = "foo"
      @lsd_personalitytype = LsdPersonalitytype.new(lsd_params)
      puts "DEBUG: New LsdPersonalitytype initialized - #{@lsd_personalitytype.inspect}"

      # Check if required fields are missing
      if lsd_params[:pt_dominanttype].blank? || lsd_params[:pt_alternativetype].blank?
        flash[:alert] = "Please provide both primary and secondary personality types"
        redirect_to new_lsd_personalitytype_path and return
      end

      respond_to do |format|
        if @lsd_personalitytype.save
          puts "DEBUG: Record saved successfully."
          flash[:notice] = "Personality type created successfully"

          if params[:comeback].to_s == "1"
            LsdUser.update_comeback("lsd_personalitytypes", session[:user_id])
            format.html { redirect_to lsd_decisions_path }
          else
            LsdUser.update_comeback("lsd_lifeprofiles", session[:user_id])
            format.html { redirect_to "#{lsd_personalitytypes_path}/show" }
          end
        else
          puts "ERROR: Validation failed - #{@lsd_personalitytype.errors.full_messages.join(', ')}"
          flash[:alert] = "Failed to create personality type"
          format.html { render action: "new" }
        end
      end

    else # Comes from help list
      # Calculate scores
      hash = {
        "chk_monkey" => params[:opt1]&.length || 0,
        "chk_squirrel" => params[:opt2]&.length || 0,
        "chk_elephant" => params[:opt3]&.length || 0,
        "chk_lion" => params[:opt4]&.length || 0,
        "chk_bear" => params[:opt5]&.length || 0,
        "chk_giraffe" => params[:opt6]&.length || 0
      }
      puts "DEBUG: Hash scores - #{hash.inspect}"

      # Sort scores in descending order
      sorted_scores = hash.sort_by { |_, v| -v }
      puts "DEBUG: Sorted scores - #{sorted_scores.inspect}"

      # Get the top two types
      first_dominant_type = sorted_scores[0][0] # First highest-scoring type
      second_dominant_type = sorted_scores[1][0] # Second highest-scoring type
      puts "DEBUG: First dominant type - #{first_dominant_type}"
      puts "DEBUG: Second dominant type - #{second_dominant_type}"

      # Find or create the record
      @lsd_personalitytype = LsdPersonalitytype.find_or_create_by(lsd_users_id: session[:user_id])
      @lsd_personalitytype.pt_dominanttype = first_dominant_type # Save first dominant type
      @lsd_personalitytype.pt_alternativetype = second_dominant_type # Save second dominant type
      puts "DEBUG: Final dominant type after assignment - #{@lsd_personalitytype.pt_dominanttype}"
      puts "DEBUG: Final alternative type after assignment - #{@lsd_personalitytype.pt_alternativetype}"

      # Validate missing fields
      if @lsd_personalitytype.pt_dominanttype.blank? || @lsd_personalitytype.pt_alternativetype.blank?
        flash[:alert] = "Unable to determine personality types. Please complete the form properly"
        redirect_to new_lsd_personalitytype_path and return
      end

      # Handle tie parameters
      if sorted_scores[0][1] == sorted_scores[1][1] # If there's a tie for the highest score
        @lsd_personalitytype.pt_tieparams = "dominant&#{first_dominant_type}-#{second_dominant_type}"
      else
        @lsd_personalitytype.pt_tieparams = "foo"
      end

      puts "DEBUG: Final LsdPersonalitytype - #{@lsd_personalitytype.inspect}"

      if @lsd_personalitytype.save
        flash[:notice] = "Personality type calculated and saved successfully"
        redirect_to "#{lsd_personalitytypes_path}/show"
      else
        puts "ERROR: Validation failed - #{@lsd_personalitytype.errors.full_messages.join(', ')}"
        flash[:alert] = "Failed to save personality type"
        redirect_to new_lsd_personalitytype_path
      end
    end
  end


  # PUT /lsd_personalitytypes/1
  def update
    @lsd_personalitytype = LsdPersonalitytype.find_by_lsd_users_id(session[:user_id])
    
    # Create a copy of the params with the additional parameter
    personality_params = lsd_personalitytype_params.to_h
    personality_params[:pt_tieparams] = "foo"
    
    # Check for blank fields
    if personality_params[:pt_dominanttype].blank? || personality_params[:pt_alternativetype].blank?
      flash[:alert] = "Please provide both Primary and Secondary Personality Types"
      return redirect_to edit_lsd_personalitytype_path(@lsd_personalitytype)
    end
    
    closedecisions = 0
    if @lsd_personalitytype.pt_tieparams == "foo" &&
       (@lsd_personalitytype.pt_dominanttype != personality_params[:pt_dominanttype] ||
        @lsd_personalitytype.pt_alternativetype != personality_params[:pt_alternativetype])
      closedecisions = 1
    end
    
    respond_to do |format|
      if @lsd_personalitytype.update(personality_params)
        LsdDecision.closeDecision(session[:user_id]) if closedecisions == 1
        flash[:notice] = "Personality type updated successfully."
        if params[:cometie] == "1"
          format.html { redirect_to "#{lsd_personalitytypes_path}/show" }
        elsif params[:comeback].to_s == "1"
          LsdUser.update_comeback("lsd_personalitytypes", session[:user_id])
          format.html { redirect_to lsd_decisions_path }
        else
          LsdUser.update_comeback("lsd_lifeprofiles", session[:user_id])
          format.html { redirect_to "#{lsd_lifeprofiles_path}/show" }
        end
      else
        flash[:alert] = "Failed to update personality type."
        format.html { render action: "edit" }
      end
    end
  end

  # DELETE /lsd_personalitytypes/1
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

  # Simplify repetitive save operations
  def render_or_redirect(action)
    respond_to do |format|
      if @lsd_personalitytype.save
        format.html { render action: action }
      else
        format.html { render action: "new" }
      end
    end
  end

  def redirect_or_render_new(path)
    respond_to do |format|
      if @lsd_personalitytype.save
        format.html { redirect_to "#{lsd_personalitytypes_path}/new/#{path}" }
      else
        format.html { render action: "new" }
      end
    end
  end
end
