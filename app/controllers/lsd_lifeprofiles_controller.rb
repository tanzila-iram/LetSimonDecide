class LsdLifeprofilesController < ApplicationController
  before_action :verify_user

  # GET /lsd_lifeprofiles
  def index
    @user_login = session[:user_login]
    @locale = session[:locale]
    @simonBubbleSays = "I will compare all your future decisions with this information, so, like a good investment, your answers will pay off down the road."

    @next_url = lsd_goals_path("/new")
    @back_url = new_lsd_userprofile_path

    @help = "lifeprofile"

    render :index
  end

  # GET /lsd_lifeprofiles/1
  def show
    @user_login = session[:user_login]
    @user_id = session[:user_id]
    @locale = session[:locale]
    @user_public_name = session[:user_publicname]
    @help = "lifeprofile_summary"

    @next_url = lsd_decisions_path
    @back_url = lsd_decisionstyles_path("/show")

    @lsd_favoriteactivity = LsdFavoriteactivity.where(lsd_users_id: session[:user_id])
    puts "@lsd_favoriteactivity : #{@lsd_favoriteactivity.inspect}"
    @g = LsdGoal.where(lsd_users_id: session[:user_id])
    @lsd_currentsituation = LsdCurrentsituation.where(lsd_users_id: session[:user_id]).order(:cs_importancelevel)
    @pt = LsdPersonalitytype.getresume_record(@user_id)
    @fa = LsdFavoriteactivity.where(lsd_users_id: session[:user_id])
    @ds = LsdDecisionstyle.getresume_record(@user_id)
    @simonBubbleSays = "I will compare all your future decisions with this information, so, like a good investment, your answers will pay off down the road."

    # Set links for profile sections
    @goals_link = @g&.empty? ? new_lsd_goal_path : edit_lsd_goal_path(@user_id)
    @situation_link = @cs.present? ? edit_lsd_currentsituation_path(@user_id) : new_lsd_currentsituation_path
    if @pt.nil?
      @personality_link = new_lsd_personalitytype_path
    else
      if @pt.pt_tieparams.to_s != "foo"
        @personality_link = lsd_personalitytypes_path("/new/tiebreak")
      else
        @actualPersonality_dominant = @pt.pt_dominanttype
        @actualPersonality_alternative = @pt.pt_alternativetype
        @typedetails = {
          "chk_monkey" => [ "hlp_monkey_imaginative", "hlp_monkey_creative", "hlp_monkey_crafter", "hlp_monkey_performer", "hlp_monkey_composer", "hlp_monkey_independent", "hlp_monkey_inventive", "hlp_monkey_intuitive", "hlp_monkey_inspired", "hlp_monkey_productive" ],
          "chk_squirrel" => [ "hlp_squirrel_careful", "hlp_squirrel_controlled", "hlp_squirrel_conscientious", "hlp_squirrel_disciplined", "hlp_squirrel_pragmatic", "hlp_squirrel_orderly", "hlp_squirrel_cautious", "hlp_squirrel_structured", "hlp_squirrel_reliable", "hlp_squirrel_perfectionist" ],
          "chk_elephant" => [ "hlp_elephant_analytical", "hlp_elephant_methodical", "hlp_elephant_practical", "hlp_elephant_scientific", "hlp_elephant_inventor", "hlp_elephant_critical_thinker", "hlp_elephant_rational", "hlp_elephant_logical", "hlp_elephant_calculating", "hlp_elephant_consistent" ],
          "chk_lion" => [ "hlp_lion_gregarious", "hlp_lion_impulsive", "hlp_lion_competitive", "hlp_lion_assertive", "hlp_lion_shrewd", "hlp_lion_outgoing", "hlp_lion_ambitious", "hlp_lion_sociable", "hlp_lion_communicative", "hlp_lion_dominant" ],
          "chk_bear" => [ "hlp_bear_respectful", "hlp_bear_selfdirected", "hlp_bear_private", "hlp_bear_stoic", "hlp_bear_solitary", "hlp_bear_thoughtful", "hlp_bear_dependable", "hlp_bear_cooperative", "hlp_bear_solicitous", "hlp_bear_conventional" ],
          "chk_giraffe" => [ "hlp_giraffe_pleasure_seeking", "hlp_giraffe_flexible", "hlp_giraffe_adventurous", "hlp_giraffe_nonconforming", "hlp_giraffe_friendly", "hlp_giraffe_impetuous", "hlp_giraffe_impulsive", "hlp_giraffe_casual", "hlp_giraffe_unconcerned", "hlp_giraffe_relaxed" ]
        }
        @personality_link = edit_lsd_personalitytype_path(@user_id)
      end
    end

    @activities_link = @fa.empty? ? new_lsd_favoriteactivity_path : edit_lsd_favoriteactivity_path(@user_id)
    @decisionstyle_link = @ds.nil? ? new_lsd_decisionstyle_path : edit_lsd_decisionstyle_path(@user_id)

    @sendEmailOk = flash[:emailok].nil? ? 0 : 1

    render :show
  end

  private

  # Strong params for LsdLifeprofile
  def lsd_lifeprofile_params
    params.require(:lsd_lifeprofile).permit(:user_id, :g_goals, :g_importance, :g_goalprogress, :g_additional_goals)
  end

  # Verify if the user session exists. If not, redirect to home.
  def verify_user
    check = LsdUser.check_session(session[:user_id], t("Emailer.simonURL"))
    if check != 0
      flash[:check_session] = 1
      redirect_to check
    end
  end
end
