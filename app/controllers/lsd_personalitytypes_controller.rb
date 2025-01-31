class LsdPersonalitytypesController < ApplicationController
  before_action :verify_user, :set_locale_and_user_login
  before_action :set_lsd_personalitytype, only: [ :show, :edit, :update ]
  before_action :set_simon_bubble_says, only: [ :helplist, :tiebreak, :show ]

  # GET /lsd_personalitytypes
  def index
    redirect_to root_path
  end

  # GET /lsd_personalitytypes/new/helplist
  def helplist
    @lsd_personalitytype = LsdPersonalitytype.new
    @simon_bubble_says = "personality_type_test"
  end

  # GET /lsd_personalitytypes/new/tiebreak
  def tiebreak
    @tie = @lsd_personalitytype.pt_tieparams
    process_tie_params
  end

  # GET /lsd_personalitytypes/1
  def show
    set_navigation_urls
    @typedetails = load_type_details
  end

  # GET /lsd_personalitytypes/new
  def new
    # Retrieve personality type for the current session user
    @personality = LsdPersonalitytype.get_personality_type(session[:user_id])

    # Check if personality data exists and is valid
    if @personality.present? && @personality.is_a?(Array) && @personality.any?
      if @personality[0].pt_tieparams != "foo"
        redirect_to "#{lsd_personalitytypes_path}/new/tiebreak" and return
      else
        redirect_to "#{lsd_personalitytypes_path}/show" and return
      end
    else
      # Initialize a new LsdPersonalitytype object if no valid personality data is found
      @lsd_personalitytype = LsdPersonalitytype.new
      @user_login = session[:user_login]
      @locale = session[:locale]
      @simonBubbleSays = "personality_type"

      respond_to do |format|
        format.html # Renders new.html.erb
      end
    end
  end

  # GET /lsd_personalitytypes/1/edit
  def edit
    # No need to do extra logic since `set_lsd_personalitytype` already loads the instance.
  end

  # POST /lsd_personalitytypes
  def create
    @lsd_personalitytype = LsdPersonalitytype.new(personality_type_params)
    @lsd_personalitytype.lsd_users_id = session[:user_id]

    if params[:fromhelp].present?
      handle_help_submission
    else
      handle_normal_submission
    end
  end

  # PUT /lsd_personalitytypes/1
  def update
    if @lsd_personalitytype.update(personality_type_params)
      close_decisions_if_needed
      handle_update_redirect
    else
      render :edit
    end
  end

  # DELETE /lsd_personalitytypes/1
  def destroy
    @lsd_personalitytype = LsdPersonalitytype.find_by_lsd_users_id(session[:user_id])
    if @lsd_personalitytype.destroy
      # Handle any cleanup needed or related actions here, if applicable
      LsdUser.cleanup_after_destroy(session[:user_id]) # Optional: Add any relevant logic for cleanup
      flash[:notice] = "Personality Type successfully deleted."
      redirect_to lsd_personalitytypes_path
    else
      flash[:alert] = "There was an error deleting the Personality Type."
      redirect_to lsd_personalitytypes_path
    end
  end

  private

  def set_locale_and_user_login
    @user_login = session[:user_login]
    @locale = session[:locale]
  end

  def set_lsd_personalitytype
    @lsd_personalitytype = LsdPersonalitytype.find_by_lsd_users_id(session[:user_id])
  end

  def set_simon_bubble_says
    @simon_bubble_says = action_name
  end

  def process_tie_params
    @temp = @tie.split("&")
    if @temp[0] == "alternative"
      @define = 1
      @type1 = @lsd_personalitytype.pt_dominanttype
      @temp2 = @temp[1].split("-")
      @type2 = @temp2[0]
      @options = "dominant type:#{@type1} -- alternative tie:#{@temp[1]}"
    else
      @define = 2
      @temp2 = @temp[1].split("-")
      @type1 = @temp2[0]
      @type2 = @temp2[1]
      @options = "dominant tie:#{@temp[1]}"
    end
  end

  def load_type_details
    {
      "chk_monkey" => [ "hlp_monkey_imaginative", "hlp_monkey_creative", "hlp_monkey_crafter", "hlp_monkey_performer", "hlp_monkey_composer", "hlp_monkey_independent", "hlp_monkey_inventive", "hlp_monkey_intuitive", "hlp_monkey_inspired", "hlp_monkey_productive" ],
      "chk_squirrel" => [ "hlp_squirrel_careful", "hlp_squirrel_controlled", "hlp_squirrel_conscientious", "hlp_squirrel_disciplined", "hlp_squirrel_pragmatic", "hlp_squirrel_orderly", "hlp_squirrel_cautious", "hlp_squirrel_structured", "hlp_squirrel_reliable", "hlp_squirrel_perfectionist" ],
      "chk_elephant" => [ "hlp_elephant_analytical", "hlp_elephant_methodical", "hlp_elephant_practical", "hlp_elephant_scientific", "hlp_elephant_inventor", "hlp_elephant_critical_thinker", "hlp_elephant_rational", "hlp_elephant_logical", "hlp_elephant_calculating", "hlp_elephant_consistent" ],
      "chk_lion" => [ "hlp_lion_gregarious", "hlp_lion_impulsive", "hlp_lion_competitive", "hlp_lion_assertive", "hlp_lion_shrewd", "hlp_lion_outgoing", "hlp_lion_ambitious", "hlp_lion_sociable", "hlp_lion_communicative", "hlp_lion_dominant" ],
      "chk_bear" => [ "hlp_bear_respectful", "hlp_bear_selfdirected", "hlp_bear_private", "hlp_bear_stoic", "hlp_bear_solitary", "hlp_bear_thoughtful", "hlp_bear_dependable", "hlp_bear_cooperative", "hlp_bear_solicitous", "hlp_bear_conventional" ],
      "chk_giraffe" => [ "hlp_giraffe_pleasure_seeking", "hlp_giraffe_flexible", "hlp_giraffe_adventurous", "hlp_giraffe_nonconforming", "hlp_giraffe_friendly", "hlp_giraffe_impetuous", "hlp_giraffe_impulsive", "hlp_giraffe_casual", "hlp_giraffe_unconcerned", "hlp_giraffe_relaxed" ]
    }
  end

  def appropriate_redirect_path
    if @personality.first.pt_tieparams != "foo"
      lsd_personalitytypes_path + "/new/tiebreak"
    else
      lsd_personalitytypes_path + "/show"
    end
  end

  def handle_help_submission
    hash = build_help_hash
    hash2 = hash.sort { |a, b| b[1] <=> a[1] }

    @dominant = hash2.select { |k, v| v >= hash2[0][1] }.transpose[0]
    if @dominant.length == 1
      @alternative = handle_alternative_submission(hash2)
    else
      @lsd_personalitytype.update(pt_tieparams: "dominant&#{ @dominant.join('-') }")
      redirect_to lsd_personalitytypes_path + "/new/tiebreak"
    end
  end

  def build_help_hash
    {
      "chk_monkey" => params[:opt1].to_a.length,
      "chk_squirrel" => params[:opt2].to_a.length,
      "chk_elephant" => params[:opt3].to_a.length,
      "chk_lion" => params[:opt4].to_a.length,
      "chk_bear" => params[:opt5].to_a.length,
      "chk_giraffe" => params[:opt6].to_a.length
    }
  end

  def handle_alternative_submission(hash2)
    hash2.delete(hash2[0])
    @alternative = hash2.select { |k, v| v >= hash2[1][1] }.transpose[0]
    if @alternative.length == 1
      @lsd_personalitytype.update(pt_dominanttype: @dominant.to_s, pt_alternativetype: @alternative.to_s, pt_tieparams: "foo")
      render :show
    else
      @lsd_personalitytype.update(pt_dominanttype: @dominant.to_s, pt_tieparams: "alternative&#{@alternative.join('-')}")
      redirect_to lsd_personalitytypes_path + "/new/tiebreak"
    end
  end

  def handle_normal_submission
    @lsd_personalitytype.update(pt_tieparams: "foo")
    if @lsd_personalitytype.save
      LsdUser.update_comeback("'lsd_personalitytypes'", session[:user_id])
      redirect_to lsd_decisions_path
    else
      render :new
    end
  end

  def close_decisions_if_needed
    if @lsd_personalitytype.pt_tieparams == "foo" && (@lsd_personalitytype.pt_dominanttype != personality_type_params[:pt_dominanttype] || @lsd_personalitytype.pt_alternativetype != personality_type_params[:pt_alternativetype])
      LsdDecision.close_decision(session[:user_id])
    end
  end

  def handle_update_redirect
    if params[:cometie] == "yes"
      redirect_to lsd_personalitytypes_path + "/new/helplist"
    else
      redirect_to lsd_personalitytypes_path + "/show"
    end
  end

  def personality_type_params
    params.require(:lsd_personalitytype).permit(:pt_dominanttype, :pt_alternativetype, :pt_tieparams)
  end
end
