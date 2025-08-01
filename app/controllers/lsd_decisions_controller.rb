class LsdDecisionsController < ApplicationController
  before_action :verify_user, except: [ :show, :likedecision ]
  before_action :set_checklist, only: [ :new, :edit ]
  before_action :set_lsd_decision, only: [ :show, :edit, :update, :destroy ]
  before_action :process_stripe_return, only: :index
  # agregado jucachap
  protect_from_forgery except: [ :create, :destroy, :update ]
  # end.jucachap

  # GET /lsd_decisions
  # presents the decision list: MY DECISIONS
  def index
    @images_lang = I18n.locale
    if params[:sid].nil?
      # Default order by 'completedate' if not valid or provided
      order_by = %w[name outcome].include?(params[:orderby]) ? params[:orderby] : "completedate"

      @lsd_decisions = LsdDecision.user_decisions(session[:user_id], order_by)
      @decision_id = session[:user_decision]

      # Preload all counts for comments and likes in a single query
      decision_ids = @lsd_decisions.pluck(:id)

      # Initialize default values for all decision IDs
      @comments_decision = Hash.new(0).merge(
        LsdDecisioncomment
          .where(lsd_decisions_id: decision_ids)
          .group(:lsd_decisions_id)
          .count
      )

      @likes_decision = Hash.new(0).merge(
        LsdDecisionlike
          .where(lsd_decisions_id: decision_ids)
          .group(:lsd_decisions_id)
          .count
      )



      @user_login = session[:user_login].to_s
      @user_public_name = session[:user_publicname]
      @g = LsdGoal.count_records(session[:user_id])
      @cs = LsdCurrentsituation.count_records(session[:user_id])
      @pt = LsdPersonalitytype.getresume_record(session[:user_id])
      @fa = LsdFavoriteactivity.count_records(session[:user_id])
      @ds = LsdDecisionstyle.getresume_record(session[:user_id])
      @tips = LsdSimontip.list_all(session[:locale])

      @hidden_tools = {
        "hide_scores" => 0,
        "hide_lifematch" => 0,
        "hide_pointofview" => 0
      }

      @simonBubbleSays = @tips.sample
      @breadcrumb = helpers.link_to t("Breadcrumbs.my_decisions"), "#"

      @recommend_ok = flash[:emailok].present?
      @reset_score_factors = flash[:reviewscorefactors].present?

      @lsd_user = LsdUser.find(session[:user_id])
      @put_button_link_accounts = @lsd_user.facebook_user_id.blank?
    else
      # JSON response for sid
      @lsd_decisions = LsdDecision.user_decisions_ws(params[:sid])
      @json_result = @lsd_decisions.map do |decision|
        {
          id: decision.id,
          creationdate: decision.d_completedate.to_s(:db)[0, 10],
          check_id: decision.lsd_checklist_id,
          name: decision.d_name,
          comeback: decision.d_seccioncomeback
        }
      end

      if @lsd_decisions.empty? || params[:disp] != "iphone"
        @json_result = {
          result: "",
          sid: "#{@cod_verify_iphone}-#{params[:sid]}",
          status: 200,
          code: 6
        }
      else
        @json_result = {
          result: @json_result,
          sid: "#{@cod_verify_iphone}-#{params[:sid]}",
          status: 200
        }
      end
    end

    respond_to do |format|
      format.html # index.html.erb
      format.json { render json: @json_result }
    end
  end

  # GET /lsd_decisions/new
  def new
    # Initialize session variables with defaults if nil
    session[:user_decisionNavigation] ||= Array.new(17)
    session[:user_decisionNewTools] ||= Array.new(3)

    # Initialize instance variabl+es for the view
    @lsd_decision = LsdDecision.new
    @lsd_checklists = LsdChecklist.list_all(I18n.locale)
    @back_url = lsd_decisions_path

    @user_login = session[:user_login]
    @decision_id = session[:user_decision]
    @decision_user = session[:user_id]
    @selected_decision_profile = 1
    @jquery = "new_lsd_decision" # Use snake_case for variable names in Rails 8

    # Hidden tools default values
    @hidden_tools = {
      hide_scores: 0,
      hide_lifematch: 0,
      hide_pointofview: 0
    }

    @simon_bubble_says = "decisionprofile" # Use snake_case for variable names

    # Assign checklist from params if provided
    @ch = params[:ch].present? ? params[:ch] : -1

    @decision_profile = "#" # Preset to #

    # Build breadcrumb navigation
    @breadcrumb = helpers.safe_join([
      view_context.link_to(t("Breadcrumbs.my_decisions"), lsd_decisions_path),
      view_context.image_tag("arrow.gif", alt: "..", width: 5, height: 9),
      view_context.link_to(t("Breadcrumbs.decision_profile"), "#")
    ], " ")

    respond_to do |format|
      format.html # new.html.erb
    end
  end

  # GET /lsd_decisions/1
  def show
    decision_id = params[:id] || params[:decision_id]
    @decision_id = decision_id || session[:user_decision]
    
    Rails.logger.info "PREVIEW DEBUG: #{params.inspect}"
    
    # Check if decision exists
    if !LsdDecision.exists?(decision_id.to_i)
      redirect_to "/pages/helpothers"
      return
    end
    
    # Load decision data
    @lsd_decision = LsdDecision.decisionresume(decision_id) 
    # Check if decision is public or preview mode is active
    if (@lsd_decision.nil? || @lsd_decision.d_public != 1) && params[:preview] != "1"
      redirect_to "/pages/helpothers"
      return
    end
    
    # Set template header visibility based on preview parameter
    @hide_templateHeader = params[:preview] == "1" ? 1 : 0
    
    # Store the formatted decision name for use in URLs
    @formatted_decision_name = @lsd_decision.d_name.to_s.strip.gsub(/COPY-/, "").gsub(/\s/, "-").gsub(/[^\w-]/, '').downcase
    
    # Continue with the rest of your existing code...
    @showmydecisionstab = session[:user_login].nil? ? 0 : 1
    @decisionId = decision_id
    @alternatives = LsdDecisionalternative.list_all(@decisionId)
    @factors = LsdDecisionfactor.list_all(@decisionId)
    @lsd_personality = LsdPersonalitytype.getresume_record(@lsd_decision.lsd_users_id)
    @lsd_decisionstyle = LsdDecisionstyle.getdecisionstyle(@lsd_decision.lsd_users_id)
    @max_bar_size = 80

        @user_login = session[:user_login].nil? ? "" : session[:user_login]
        @simonBubbleSays = "summary_analytics"
        @breadcrumb = helpers.safe_join([
          view_context.link_to(t("Breadcrumbs.page_helpothers"), "/pages/helpothers"),
          view_context.image_tag("arrow.gif", alt: "..", width: 5, height: 9),
          view_context.link_to(t("Breadcrumbs.decision_summary"), "#")
        ], " ")
        
        @page_title = "Let Simon Decide - #{@lsd_decision.d_name}"

        temp = @lsd_decision.d_creationdate.strftime("%Y-%m-%d").split(" ")
        temp2 = temp[0].split("-")
        monthtemp = I18n.t("date.month_names").compact
        month_name = monthtemp[temp2[1].to_i]


        if session[:locale].to_s=="en-US"
           case temp2[2].to_s
           when "01" then  dateday="st"
           when "02" then  dateday="nd"
           when "03" then  dateday="rd"
           else
                dateday="th"
           end
          @decisionCreateDate = monthtemp[temp2[1].to_i].to_s+" "+temp2[2].to_s+"#{dateday} - "+temp2[0].to_s
        else
          @decisionCreateDate = monthtemp[temp2[1].to_i].to_s+" "+temp2[2].to_s+" - "+temp2[0].to_s
        end

        @decision_user = LsdUserprofile.getuserpublicname(@lsd_decision.lsd_users_id)

        @total = Hash.new
        @name = Hash.new
        @factorsSort = Hash.new
        @name_factor = Hash.new
        @importance_factor = Hash.new
        @factorsScore = Hash.new
        @lifematch = Hash.new
        @pointsofView = Hash.new
        # do alternatives hash table
        for alternative in @alternatives do
          @total["#{alternative.id}"] = 0
          @name["#{alternative.id}"] = alternative.da_name
        end

          # do factors hash table / for score factors graph
          actualfactors = Array.new # contains the factor id list
          i=0
          for factor in @factors do
            @factorsSort["#{factor.id}"] = 0
            @name_factor["#{factor.id}"] = factor.df_name
            @importance_factor["#{factor.id}"] = factor.df_importance
            actualfactors[i] = factor.id
            i = i+1
          end

        # available tools
        @tools = @lsd_decision.d_selectedtools_text.split ","


        # best option higher than the next best option
        @bestalternative = @lsd_decision.d_bestoption > 0 ? @name["#{@lsd_decision.d_bestoption}"] : ("<span class=\"bold\">" + (t "section.My_Decisions.txt_upps_tie") + "</span>").html_safe

        LsdDecision.retrieveTotals(@total, @factorsSort, actualfactors, @importance_factor, @factorsScore, @lifematch, @pointsofView, @name, @decisionId, @tools)

        # sort all scores
        @min_to_max = @total.sort_by { |k, v| v } # sort the hash min to max
        @percentaje= @min_to_max[@min_to_max.size-1][1]==0 ? 0:@min_to_max[@min_to_max.size-2][1]==0 ? 100:(((@min_to_max[@min_to_max.size-1][1].to_f/@min_to_max[@min_to_max.size-2][1].to_f)-1.to_f)*100.to_f).round
        # for relative percentage bar graph
        @dividedby = @min_to_max[@min_to_max.size-1][1]==0 ? 1:@min_to_max[@min_to_max.size-1][1]
        @max_bar_size_new = @min_to_max[@min_to_max.size-1][1]>80 ? @max_bar_size : @min_to_max[@min_to_max.size-1][1]

        # calculate score totals for summary
        @total_scores=Array.new(3, 0)
        @star_scores=Array.new
        if @tools.include?("chk_selectedtools_myscores") && (@factorsSort.size>0 && @factorsScore.size>0)
          LsdDecision.calculateSummaryScores(@total_scores, @star_scores, @min_to_max, @factorsScore, @factorsSort, "/")
        end
        # calculate life match totals for summary
        @total_life=Array.new(3, 0)
        @star_life=Array.new
        if @tools.include?("chk_selectedtools_mylifematch")
          LsdDecision.calculateSummaryLifeMatch(@total_life, @star_life, @min_to_max, @lifematch, "/")
        end
        # calculate points of view totals for summary
        @total_points=Array.new(3, 0)
        @star_points=Array.new
        if @tools.include?("chk_selectedtools_mypointsofview")
          LsdDecision.calculateSummaryPointsofView(@total_points, @star_points, @min_to_max, @pointsofView, "/")
        end

        if session[:locale].nil?
          session[:locale]=I18n.locale
        end

        # -----------  LEFT MENU IS NOT VISIBLE BUT DO NOT DELETE ---------------
        # verify if life profile has data for using the life match tool
        @hidden_tools = Hash.new
        LsdDecision.hide_tools(params[:decision_id], @hidden_tools)
        @selected_summary_analytics = 1

        if session[:user_decisionNavigation].nil?
            session[:user_decisionNavigation]=Array.new
        end
        if session[:user_decisionNewTools]
            session[:user_decisionNewTools] = Array.new(3)
        end

        if !@lsd_personality.nil?
          typedetails = {}
          typedetails["chk_monkey"] = [ "hlp_monkey_imaginative", "hlp_monkey_creative", "hlp_monkey_crafter", "hlp_monkey_performer", "hlp_monkey_composer", "hlp_monkey_independent", "hlp_monkey_inventive", "hlp_monkey_intuitive", "hlp_monkey_inspired", "hlp_monkey_productive" ]
          typedetails["chk_squirrel"] = [ "hlp_squirrel_careful", "hlp_squirrel_controlled", "hlp_squirrel_conscientious", "hlp_squirrel_disciplined", "hlp_squirrel_pragmatic", "hlp_squirrel_orderly", "hlp_squirrel_cautious", "hlp_squirrel_structured", "hlp_squirrel_reliable", "hlp_squirrel_perfectionist" ]
          typedetails["chk_elephant"] = [ "hlp_elephant_analytical", "hlp_elephant_methodical", "hlp_elephant_practical", "hlp_elephant_scientific", "hlp_elephant_inventor", "hlp_elephant_critical_thinker", "hlp_elephant_rational", "hlp_elephant_logical", "hlp_elephant_calculating", "hlp_elephant_consistent" ]
          typedetails["chk_lion"] = [ "hlp_lion_gregarious", "hlp_lion_impulsive", "hlp_lion_competitive", "hlp_lion_assertive", "hlp_lion_shrewd", "hlp_lion_outgoing", "hlp_lion_ambitious", "hlp_lion_sociable", "hlp_lion_communicative", "hlp_lion_dominant" ]
          typedetails["chk_bear"] = [ "hlp_bear_respectful", "hlp_bear_selfdirected", "hlp_bear_private", "hlp_bear_stoic", "hlp_bear_solitary", "hlp_bear_thoughtful", "hlp_bear_dependable", "hlp_bear_cooperative", "hlp_bear_solicitous", "hlp_bear_conventional" ]
          typedetails["chk_giraffe"] = [ "hlp_giraffe_pleasure_seeking", "hlp_giraffe_flexible", "hlp_giraffe_adventurous", "hlp_giraffe_nonconforming", "hlp_giraffe_friendly", "hlp_giraffe_impetuous", "hlp_giraffe_impulsive", "hlp_giraffe_casual", "hlp_giraffe_unconcerned", "hlp_giraffe_relaxed" ]

          @title_domiant = ""
          @title_alternative = ""
          typedetails.each do |key, value|
            if key == @lsd_personality.pt_dominanttype.to_s
              value.each do |typedetail|
               @title_domiant += (t "section.Personality.#{typedetail}")+"<br />"
              end # end value.each
            end # end if
            if key == @lsd_personality.pt_alternativetype.to_s
              value.each do |typedetail|
                @title_alternative += (t "section.Personality.#{typedetail}")+"<br />"
              end # end value.each
            end # end if
          end # end typedetails.each
        end # end if personality not nil

        # SECTION OF COMMENTS

        # ubicar aqui los mensajes relacionados a la decision actual
        @comments = false
        @total_comments = 0

        # Use `where` instead of `find` to avoid raising an exception
        @lsd_decisioncomments = LsdDecisioncomment.where(
          "lsd_decisions_id = ? and state = 'active'", params[:decision_id]
        ).order("dc_creationdate DESC")

        if @lsd_decisioncomments.any?
          @comments = true
          @total_comments = @lsd_decisioncomments.size
        end

        # Fetch likes for the decision, grouped by dl_like
        @likes_decision = LsdDecisionlike
        .where(lsd_decisions_id: params[:decision_id])
        .group(:dl_like)
        .order(:dl_like)
        .count # Use `.count` to get a hash of { dl_like => total }

        # Initialize an array to store the totals
        # Determine the maximum dl_like value to size the array
        max_dl_like = @likes_decision.keys.max || 0
        @likes_decision_2 = Array.new(max_dl_like, 0)

        # Populate the array with the totals
        @likes_decision.each do |dl_like, total|
        @likes_decision_2[dl_like - 1] = total
        end

        # Check if the current user has liked the decision
        @like_this_decision = 0
        if session[:user_id].present?
        var_tmp = LsdDecisionlike
          .find_by(lsd_decisions_id: params[:decision_id], lsd_users_id: session[:user_id])
        @like_this_decision = var_tmp&.dl_like.to_i
        end

        @hidden_buttons = false
        if !cookies[:local_like].nil?
          @pares_likes = cookies[:local_like].to_s.split("$")
          @pares_likes2 = Array.new(@pares_likes.size)
          i = 0
          for par_like in @pares_likes do
            @pares_likes2[i] = par_like.to_s.split("&")
            if @pares_likes2[i][0].to_s == @decisionId.to_s
              @hidden_buttons = true
              @like_selected = @pares_likes2[i][1].to_i
            end
            i += 1
          end
        end

        # para saber si el user is propietario de la decision
        @owner_this_decision = LsdDecision.where(lsd_users_id: session[:user_id], id: @decisionId).exists?        # si se da click desde un email de notificacion de comentario realizado a una decision
        # se crea una cookie para que cuando el usuario se logee quede en la misma decision listo para responder (si lo desea).
        cookies[:tocommentsback] = "/show/#{params[:decision_id]}#subtitle" if !params[:from].nil? && params[:from].to_s == "emailcomment" && session[:user_id].nil?     
  end

  # GET /lsd_decisions/show/recommendsimon
  def recommendsimon
    @jQuery = "new_lsd_emailer"
    @simonBubbleSays = "recomends"
  end


   # GET /lsd_decisions/show/activatedecision
   def activatedecision
    LsdLifeprofilehistory.updateHistory(session[:user_id], session[:user_decision], params)
    LsdDecision.openDecision(session[:user_decision])
    redirect_to lsd_decisions_path+"/"+session[:user_decision]+"/edit"
   end

  # GET /lsd_decisions/show/decisiongoto
  def decisiongoto
    # 1) Must have params[:d], [:n], [:cb]
    unless params[:d] && params[:n] && params[:cb]
      return redirect_to lsd_decisions_path, alert: "Missing decision parameters."
    end

    # 2) Seed the session
    session[:user_decision]       = params[:d]
    session[:user_decisionName]   = params[:n]
    session[:user_decisionLanguage] = params[:dlang]
    init_navigation_and_tools(session[:user_decision])

    # 3) Handle “copy” first
    if params[:c] == "1"
      original = LsdDecision.find(session[:user_decision])
      copy     = original.duplicate!

      # Reset session for the new copy
      session[:user_decision]         = copy.id
      session[:user_decisionName]     = copy.d_name
      session[:user_decisionNewTools] = [1,1,1]
      session[:user_decisionNavigation] = [
        1, 1, 1,
        session[:user_decisionNavigation][3],
        1
      ]
      LsdLifeprofilehistory.create_history(session[:user_id], copy.id)

      return redirect_to(
        lsd_decisions_path
        # notice: "Copied decision “#{copy.d_name}”; you’ll find it in your list below."
      )
    end

    # 4) Action‐plan shortcut
    if params[:ap].present?
      # cb already holds “/lsd_decisions/show/decisionoutcome”
        path = params[:cb].start_with?("/") ? params[:cb] : "/#{params[:cb]}"
      return redirect_to path
    end

    # 5) Blocked‐decision branches
    if params[:bd] == "true"
      if params[:bo].to_i > 0
        # finished decision: just show summary
        return redirect_to("#{lsd_decisions_path}/show/decisionsummary")
      else
        # reactivate
        target = LsdDecision.verifyLifeMatch_data(session[:user_decision]) == 0 ?
                 "#{lsd_decisions_path}/show/activatedecision?foo=1" :
                 "#{lsd_decisions_path}/show/decisionprocess"
        return redirect_to target
      end
    end

    # 6) score‐factor flag
    if params[:fflag] == "1"
      first_alt = LsdDecisionscorefactor.list_all(session[:user_decision]).first
      return redirect_to edit_lsd_decisionscorefactor_path(first_alt[:lsd_decisionalternatives_id])
    end

    # 7) Non-blocked, non-copy path: dispatch based on cb
    case params[:cb]
    when "lsd_decisions" then
      return redirect_to "#{lsd_decisions_path}/#{session[:user_decision]}/edit"
    when "lsd_decisionalternatives" then
      return redirect_to "#{lsd_decisionalternatives_path}/#{session[:user_decision]}/edit"
    when "lsd_decisionfactors" then
      return redirect_to "#{lsd_decisionfactors_path}/#{session[:user_decision]}/edit"
    when "lsd_decisionscorefactors" then
      first_alt = LsdDecisionscorefactor.list_all(session[:user_decision]).first
      return redirect_to edit_lsd_decisionscorefactor_path(first_alt[:lsd_decisionalternatives_id])
    when "lsd_decisionmatchgoals" then
      first_goal = LsdDecisionmatchgoal.list_all(session[:user_decision]).first
      return redirect_to edit_lsd_decisionmatchgoal_path(first_goal[:lsd_goals_id])
    when "lsd_decisionmatchsituations" then
      first_sit = LsdDecisionmatchsituation.list_all(session[:user_decision]).first
      return redirect_to edit_lsd_decisionmatchsituation_path(first_sit[:lsd_currentsituations_id])
    when "lsd_decisionmatchpersonalities" then
      return redirect_to edit_lsd_decisionmatchpersonality_path(session[:user_decision])
    when "lsd_decisionmatchactivities" then
      return redirect_to edit_lsd_decisionmatchactivity_path(session[:user_decision])
    when "lsd_decisionpointofviews" then
      return redirect_to edit_lsd_decisionpointofview_path(session[:user_decision])
    else
      # ensure we have a leading slash so Rails treats this as an internal path
      path = params[:cb].start_with?("/") ? params[:cb] : "/#{params[:cb]}"
      return redirect_to path
    end

  rescue ActiveRecord::RecordNotFound
    redirect_to lsd_decisions_path, alert: "Decision not found."
  end

  # GET /lsd_decisions/show/yourprocess
  # DECISION PROCESS
  def decisionprocess
    @selected_decision_check = 1  # Left menu selected link
    @simonBubbleSays = "decision_process"
    @decisionCreateDate = format_decision_creation_date(@lsd_decision.d_creationdate)

    if @lsd_decision.d_blocked
      handle_blocked_decision
    else
      handle_unblocked_decision
    end

    @resetScoreFactors = flash[:reviewscorefactors].nil? ? 0 : 1

    respond_to do |format|
      if params[:cb].to_s == "1"
        format.html { redirect_to lsd_decisions_path }
      else
        format.html # tools.html.erb
      end
    end
  end

  def simonsays
    #new jucachap
    conexion_off = false
    if !params[:disp].nil? && params[:disp].strip != "" && params[:disp] == "iphone" #validacion correcta para parametros pasados por GET

      conexion_off = true
    end

    if conexion_off
      @decisionId = params[:dec_id]
      temp = false
    else
    #end jucachap

    @user_login = session[:user_login]
    @decisionName = session[:user_decisionName]
    @decisionId = session[:user_decision]
    @simonBubbleSays = "simon_says"

    temp = session[:user_decisionNewTools][0]==1 || session[:user_decisionNewTools][1]==1 || session[:user_decisionNewTools][2]==1

    #new jucachap
    end
    #end jucachap

    #if ( session[:user_decisionNewTools][0]==1 || session[:user_decisionNewTools][1]==1 || session[:user_decisionNewTools][2]==1 )
    if( temp )
        redirect_to edit_lsd_decision_path(@decisionId)
    else
      @decisionAlternatives = LsdDecisionalternative.list_all(@decisionId)    # for alternative name

      total = Hash.new
      name = Hash.new
      importance_factor = Hash.new
      total_factor = Hash.new #this hash is not used here but it is necessary
      actualfactors = LsdDecisionfactor.list_all(@decisionId) #Array.new #this array is not used here but it is necessary

      for alternative in @decisionAlternatives do
         total["#{alternative.id}"] = 0
         name["#{alternative.id}"] = alternative.da_name
      end

      total_scores = Hash.new
      total_lifematch = Hash.new
      total_pointofview = Hash.new

      @lsd_decision = LsdDecision.decisionresume(@decisionId)
      #available tools
      @tools = @lsd_decision.d_selectedtools_text.split ","

      LsdDecision.retrieveTotals(total, total_factor, actualfactors, importance_factor, total_scores, total_lifematch, total_pointofview, name, @decisionId, @tools)

      @alternativebestOption = Hash.new

      LsdDecision.selectBestOption(total, @alternativebestOption)
      alternativeSelected = @alternativebestOption["alternativeSelected"] #@temp[@temp.size-1][0] #get the last sub array key
      @alternativeName = alternativeSelected > 0 ? name["#{alternativeSelected}"] : (t 'section.My_Decisions.txt_upps_tie')
      alternativesTie = alternativeSelected < 0 ? @alternativebestOption["alternativesTie"] : "foo"

      #update the decision best option
      LsdDecision.updateSelectedAlternative(@decisionId, alternativeSelected, alternativesTie)
      LsdDecision.update_comeback("'lsd_decisions/show/decisionsummary'", @decisionId)

      #new jucachap
      if !conexion_off
      #end jucachap
        #update to the last menu option
        for i in 11..13 do
          session[:user_decisionNavigation][i]=1
        end
        if(@lsd_decision.lsd_checklist_id!=0)
          hasresources = LsdChecklist.has_resources(@lsd_decision.lsd_checklist_id)

          if !hasresources.nil? && hasresources[0].resources==1
            session[:user_decisionNavigation][14]=@lsd_decision.lsd_checklist_id
          end
        end
        LsdDecision.updateSectionCreated(session[:user_decisionNavigation], @decisionId)
      #new jucachap
      else
        LsdDecision.updateSectionCreated([1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 1, 1, 1, 0, nil, nil], @decisionId)
      end
      #end jucachap

      @selected_simon_says = 1

      #here is necesary for breadcrumbs
      #verify if life profile has data for using the life match tool
      @hidden_tools = Hash.new
      LsdDecision.hide_tools(@decisionId, @hidden_tools)

      @breadcrumb = "<a href=\""+lsd_decisions_path+"\"> #{t 'Breadcrumbs.my_decisions'}</a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" />
      <a href=\""+edit_lsd_decision_path(@decisionId)+"\">#{t 'Breadcrumbs.decision_profile'} </a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" />
      <a href=\""+lsd_decisions_path+"/new/tools\"> #{t 'Breadcrumbs.decision_tools'} </a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" />
      <a href=\""+edit_lsd_decisionalternative_path(@decisionId)+"\">#{t 'Breadcrumbs.decision_alternatives'}</a>"
      if(@hidden_tools["hide_scores"]==0)
        @breadcrumb = @breadcrumb+" <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /><a href=\""+edit_lsd_decisionfactor_path(@decisionId)+"\">#{t 'Breadcrumbs.decision_factors'}</a>"
      end
      if(@hidden_tools["hide_scores"]==0)
        @breadcrumb = @breadcrumb+" <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /><a href=\""+new_lsd_decisionscorefactor_path+"\">#{t 'Breadcrumbs.decision_scorefactors'}</a>"
      end
      if(@hidden_tools["hide_lifematch"]==0)
        @breadcrumb = @breadcrumb+" <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /><a href=\""+new_lsd_decisionmatchgoal_path+"\">#{t 'Breadcrumbs.decision_lifematch'}</a>"
      end
      if(@hidden_tools["hide_pointofview"]==0)
        @breadcrumb = @breadcrumb+" <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /><a href=\""+edit_lsd_decisionpointofview_path(@decisionId)+"\">#{t 'Breadcrumbs.decision_pointsofview'}</a>"
      end
      @breadcrumb = @breadcrumb+" <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /><a href=\"#\">#{t 'Breadcrumbs.decision_simonsays'}</a>"


      respond_to do |format|
        #new jucachap
        if !conexion_off
        #end jucachap
          format.html # simonsays.html.erb
        #new jucachap
        else
          if alternativesTie != "foo"
            @alternatives_tie = ", \"alternatives_tie\" : \"#{alternativesTie}\""
          else
            @alternatives_tie = ""
          end
          format.html { render :text => "{\"result\" : [ { \"best_alternative_id\" : \"#{alternativeSelected}\", \"best_alternative_name\" : \"#{@alternativeName}\"#{@alternatives_tie} } ], \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\", \"status\" : \"200\" }" }
        end
        #end jucachap
      end
    end
  end

  # GET /lsd_decisions/show/decisionsummary
  def decisionsummary

    @decision_name = session[:user_decisionName]
    @decision_id = session[:user_decision]
    Rails.logger.debug "SESSION: #{session.to_hash.inspect}"
    if !params[:disp].nil? && params[:disp].strip != "" && params[:disp] == "iphone" #validacion correcta para parametros pasados por GET
      web = 0
      params[:web] = 0
      #@request.accept = "application/json"
      @user_login = ""
      @decisionId = params[:dec_id]
      @user_public_name = ""
      @simonBubbleSays = ""
      locale = "en-US"
    else
      web = 1
      params[:web] = 1
      @user_login = session[:user_login]
      @decisionId = session[:user_decision]
      @user_public_name = session[:user_publicname]
      locale = session[:locale]
    end

    if web == 1 && (session[:user_decisionNewTools][0]==1 || session[:user_decisionNewTools][1]==1 || session[:user_decisionNewTools][2]==1 )
      redirect_to edit_lsd_decision_path(@decisionId)
    else
      @lsd_decision = LsdDecision.decisionresume(@decisionId)
      puts "@lsd_decision>>>>>>>>>>>: #{@lsd_decision.inspect}"
      @alternatives = LsdDecisionalternative.list_all(@decisionId)
      @factors = LsdDecisionfactor.list_all(@decisionId)
      puts "@factors>>>>>>>>>>>: #{@factors.inspect}"

      @lsd_personality = LsdPersonalitytype.getresume_record(session[:user_id]) if web == 1
      @lsd_decisionstyle = LsdDecisionstyle.getdecisionstyle(session[:user_id]) if web == 1

      temp = @lsd_decision.d_creationdate.strftime("%Y-%m-%d").split("-")
      monthtemp = I18n.t('date.month_names')

      if locale == "en-US"
        day = temp[2].to_i  # Use temp[2], not temp2[2]
        if day.between?(1, 31)
          case day
            when 1, 21, 31 then dateday = "st"
            when 2, 22     then dateday = "nd"
            when 3, 23     then dateday = "rd"
            else                dateday = "th"
          end
          day_display = day.to_s  # Or "%02d" % day to keep leading zero
          @decisionCreateDate = "#{monthtemp[temp[1].to_i]} #{day_display}#{dateday} - #{temp[0]}"
        else
          @decisionCreateDate = "#{monthtemp[temp[1].to_i]} #{temp[2]} - #{temp[0]}"  # Fallback
        end
      else
        @decisionCreateDate = "#{monthtemp[temp[1].to_i]} #{temp[2]} - #{temp[0]}"  # Non-US format
      end
      @total = Hash.new
      @name = Hash.new
      @factorsSort = Hash.new
      @name_factor = Hash.new
      @importance_factor = Hash.new
      @factorsScore = Hash.new
      @lifematch = Hash.new
      @pointsofView = Hash.new
      #do alternatives hash table
      for alternative in @alternatives do
        @total["#{alternative.id}"] = 0
        @name["#{alternative.id}"] = alternative.da_name
      end

      #do factors hash table / for score factors graph
        actualfactors = Array.new #contains the factor id list
        i=0
        for factor in @factors do
          @factorsSort["#{factor.id}"] = 0
          @name_factor["#{factor.id}"] = factor.df_name
          @importance_factor["#{factor.id}"] = factor.df_importance
          actualfactors[i] = factor.id
          i = i+1
        end

      #verify which tools ara available
      @hidden_tools = Hash.new
      #inicialize hide value
      @hidden_tools["hide_scores"] = 1
      @hidden_tools["hide_lifematch"] = 1
      @hidden_tools["hide_pointofview"] = 1

      #available tools
      @tools = @lsd_decision.d_selectedtools_text.split ","

    #      @bestalternative = @lsd_decision.d_bestoption > 0 ? @name["#{@lsd_decision.d_bestoption}"] : "<span class=\"bold\">"+(t 'section.My_Decisions.txt_upps_tie')+"</span>"

      LsdDecision.retrieveTotals(@total, @factorsSort, actualfactors, @importance_factor, @factorsScore, @lifematch, @pointsofView, @name, @decisionId, @tools)

      #sort all scores
      # @min_to_max = @total.sort_by {|k,v| v} #sort the hash min to max
      # sort all scores, mapping any NaN → 0.0
      @min_to_max = @total
        .transform_values { |v| v.to_f.nan? ? 0.0 : v }
        .sort_by { |_k, v| v }


      #best option higher than the next best option
      @percentaje= @min_to_max[@min_to_max.size-1][1]==0 ? 0 : @min_to_max[@min_to_max.size-2][1]==0 ? 100 : (((@min_to_max[@min_to_max.size-1][1].to_f/@min_to_max[@min_to_max.size-2][1].to_f)-1.to_f)*100.to_f)
      #for relative percentage bar graph
      @dividedby = @min_to_max[@min_to_max.size-1][1]==0 ? 1 : @min_to_max[@min_to_max.size-1][1]
      @max_bar_size = 80
      @max_bar_size_new = @min_to_max[@min_to_max.size-1][1]>80 ? @max_bar_size : @min_to_max[@min_to_max.size-1][1]

      if @percentaje >= 0 && @percentaje < 1
        if @tools == "chk_selectedtools_myscores,chk_selectedtools_mylifematch,chk_selectedtools_mypointsofview"
          @simonBubbleSays = I18n.t("section.SimonBubble.summary_analytics_tie_useall")
        else
          @simonBubbleSays = I18n.t("section.SimonBubble.summary_analytics_tie_email")
        end
      elsif @percentaje >= 1 && @percentaje <= 10
       @simonBubbleSays = I18n.t("section.SimonBubble.summary_analytics_1_to_10")
      elsif @percentaje > 10 && @percentaje <= 30
        @simonBubbleSays = I18n.t("section.SimonBubble.summary_analytics_10_to_30")
      else
        @simonBubbleSays = I18n.t("section.SimonBubble.summary_analytics_30_more")
      end

      #calculate score totals for summary
      @total_scores=Array.new(3,0)
      @star_scores=Array.new
      if @tools.include?("chk_selectedtools_myscores") && (@factorsSort.size>0 && @factorsScore.size>0)
        LsdDecision.calculateSummaryScores(@total_scores,@star_scores,@min_to_max,@factorsScore,@factorsSort,"/")
        @hidden_tools["hide_scores"] = 0
      end
      #calculate life match totals for summary
      @total_life=Array.new(3,0)
      @star_life=Array.new
      if @tools.include?("chk_selectedtools_mylifematch")
        LsdDecision.calculateSummaryLifeMatch(@total_life,@star_life,@min_to_max,@lifematch,"/")
        @hidden_tools["hide_lifematch"] = 0
      end
      #calculate points of view totals for summary
      @total_points=Array.new(3,0)
      @star_points=Array.new
      if @tools.include?("chk_selectedtools_mypointsofview")
        LsdDecision.calculateSummaryPointsofView(@total_points,@star_points,@min_to_max,@pointsofView,"/")
        @hidden_tools["hide_pointofview"] = 0
      end

      @selected_summary_analytics = 1
      #for lef menu navigation
      @decision_profile = lsd_decisions_path+"/#{@decisionId}/edit"

      @sendEmailOk = flash[:emailok].nil? ? 0 : 1

      @breadcrumb = view_context.safe_join([
        view_context.link_to(t('Breadcrumbs.my_decisions'), lsd_decisions_path),
        view_context.image_tag('arrow.gif', alt: '..', width: 5, height: 9),
        view_context.link_to(@lsd_decision.d_name, '#'),
        view_context.image_tag('arrow.gif', alt: '..', width: 5, height: 9),
        view_context.link_to(t('Breadcrumbs.decision_summary'), '#')
      ], ' ')



      if !@lsd_personality.nil?
        typedetails = {}
        typedetails["chk_monkey"] = ["hlp_monkey_imaginative", "hlp_monkey_creative", "hlp_monkey_crafter", "hlp_monkey_performer", "hlp_monkey_composer", "hlp_monkey_independent", "hlp_monkey_inventive", "hlp_monkey_intuitive", "hlp_monkey_inspired", "hlp_monkey_productive"]
        typedetails["chk_squirrel"] = ["hlp_squirrel_careful", "hlp_squirrel_controlled", "hlp_squirrel_conscientious", "hlp_squirrel_disciplined", "hlp_squirrel_pragmatic", "hlp_squirrel_orderly", "hlp_squirrel_cautious", "hlp_squirrel_structured", "hlp_squirrel_reliable", "hlp_squirrel_perfectionist"]
        typedetails["chk_elephant"] = ["hlp_elephant_analytical", "hlp_elephant_methodical", "hlp_elephant_practical", "hlp_elephant_scientific", "hlp_elephant_inventor", "hlp_elephant_critical_thinker", "hlp_elephant_rational", "hlp_elephant_logical", "hlp_elephant_calculating", "hlp_elephant_consistent"]
        typedetails["chk_lion"] = ["hlp_lion_gregarious", "hlp_lion_impulsive", "hlp_lion_competitive", "hlp_lion_assertive", "hlp_lion_shrewd", "hlp_lion_outgoing", "hlp_lion_ambitious", "hlp_lion_sociable", "hlp_lion_communicative", "hlp_lion_dominant"]
        typedetails["chk_bear"] = ["hlp_bear_respectful", "hlp_bear_selfdirected", "hlp_bear_private", "hlp_bear_stoic", "hlp_bear_solitary", "hlp_bear_thoughtful", "hlp_bear_dependable", "hlp_bear_cooperative", "hlp_bear_solicitous", "hlp_bear_conventional"]
        typedetails["chk_giraffe"] = ["hlp_giraffe_pleasure_seeking", "hlp_giraffe_flexible", "hlp_giraffe_adventurous", "hlp_giraffe_nonconforming", "hlp_giraffe_friendly", "hlp_giraffe_impetuous", "hlp_giraffe_impulsive", "hlp_giraffe_casual", "hlp_giraffe_unconcerned", "hlp_giraffe_relaxed"]

        @title_domiant = ""
        @title_alternative = ""
        typedetails.each do |key,value|
          if(key == @lsd_personality.pt_dominanttype.to_s)
            value.each do |typedetail|
              @title_domiant = (@title_domiant.to_s + (t("section.Personality.#{typedetail}") + "<br />").html_safe).html_safe            end #end value.each
          end #end if
          if(key == @lsd_personality.pt_alternativetype.to_s)
            value.each do |typedetail|
              @title_alternative = (@title_alternative.to_s + (t("section.Personality.#{typedetail}")+"<br />").html_safe).html_safe
            end #end value.each
          end #end if
        end #end typedetails.each
     end #end if personality not nil

     @alert_nextbutton = (params[:alert] && params[:alert]=="1")? 1 : 0

      #SECTION OF RESOURCES
      @checklist_resources = LsdResource.list_all(@lsd_decision.lsd_checklist_id) if !@lsd_decision.lsd_checklist_id.nil? && @lsd_decision.lsd_checklist_id != 0
      @commissions_resources = LsdResource.list_allCommissionResources(@lsd_decision.lsd_checklist_id) if !@lsd_decision.lsd_checklist_id.nil? && @lsd_decision.lsd_checklist_id != 0
      @show_resources = (@checklist_resources.nil? || @checklist_resources.empty?) ? false : true
      #END


      #SECTION OF COMMENTS
      #ubicar aqui los mensajes relacionados a la decision actual
      @comments = false
      @total_comments = 0
      @lsd_decisioncomments = LsdDecisioncomment.where(lsd_decisions_id: @decisionId).order(dc_creationdate: :desc)
      # @lsd_decisioncomments = LsdDecisioncomment.find(:all, :conditions => ["lsd_decisions_id = ?", @decisionId], :order => "dc_creationdate DESC")
      if !@lsd_decisioncomments.empty?
        @comments = true
        @total_comments = @lsd_decisioncomments.size
      end
      #fin ubicar

      @likes_decision = LsdDecisionlike
      .select("dl_like, COUNT(dl_like) AS total")
      .where(lsd_decisions_id: @decisionId)
      .group("dl_like")
      .order("dl_like ASC")

      # @likes_decision = LsdDecisionlike.find(:all, :select => "dl_like, count(dl_like) as total", :conditions => ["lsd_decisions_id = ?", @decisionId], :group => "dl_like", :order => "dl_like ASC")
      # @likes_decision_2 = Array.new(@likes_decision.size)
      # @likes_decision_2 = Array.new(@likes_decision.size.to_i)
      @likes_decision_2 = Array.new
      @likes_decision.each do |like_decision|
        index = like_decision.dl_like.to_i - 1
        @likes_decision_2[index] = like_decision.total
      end

      # for like_decision in @likes_decision do
      #   @likes_decision_2[like_decision.dl_like-1] = like_decision.total
      # end

      @like_this_decision = 0
      if session[:user_id].present?
        var_tmp = LsdDecisionlike
          .where(lsd_decisions_id: @decisionId, lsd_users_id: session[:user_id])
          .select(:dl_like)
          .first

        @like_this_decision = var_tmp&.dl_like.to_i
      end

      #end comments section


      #se hace el render segun la necesidad especificada (webservice => json, sistema web => html)
      if web == 1
          @bestalternative = @lsd_decision.d_bestoption > 0 ? @name["#{@lsd_decision.d_bestoption}"] : ("<span class=\"bold\">" + (t "section.My_Decisions.txt_upps_tie") + "</span>").html_safe

          respond_to do |format|
            format.html # new.html.erb
          end
      else
          @bestalternative = @lsd_decision.d_bestoption > 0 ? @name["#{@lsd_decision.d_bestoption}"] : (t 'section.My_Decisions.txt_upps_tie')
          str_resultsbyalternatives = ""

          factors_in_order = @factorsSort.sort { |a,b| b[1]<=>a[1] }

          for alter in @alternatives do
            str_resultsbyalternatives += "{ \"id\" : \"#{alter.id}\", \"name\" : \""+@name["#{alter.id}"].to_s+"\", \"results\" : [ "
            #for factor2 in @factors do
            #  str_resultsbyalternatives += "{ \"id\" : \"#{factor2.id}\", \"name\" : \"#{factor2.df_name}\", \"points\" : \""+@factorsSort["#{alter.id}_#{factor2.id}"].to_s+"\" }, "
            #end
            factors_in_order.each do |elem|
              if elem[0].split("_")[0] == alter.id.to_s
                factor_name = ""
                @factors.each{ |factor| factor_name = factor.df_name.to_s if factor.id.to_s == elem[0].split("_")[1] }
                str_resultsbyalternatives += "{ \"id\" : \"#{elem[0].split("_")[1]}\", \"name\" : \"#{factor_name}\", \"points\" : \""+elem[1].to_s+"\" }, "
              end
            end
            str_resultsbyalternatives = str_resultsbyalternatives[0, str_resultsbyalternatives.size - 2]
            str_resultsbyalternatives += " ], \"simon_points\" : \""+@factorsScore["#{alter.id}"].round(2).to_s+"\" }, "
          end
          str_resultsbyalternatives = str_resultsbyalternatives[0, str_resultsbyalternatives.size - 2]

          str_2 = ""
          (@min_to_max.size).downto(0) do |pos|
            if pos-1 >= 0
              str_2 += "{ \"id\" : \"" + @min_to_max[pos-1][0].to_s + "\", \"name\" : \""+@name["#{@min_to_max[pos-1][0]}"].to_s+"\",  \"value\" : \"" + @min_to_max[pos-1][1].round(2).to_s + "\" }, "
            end
          end
          str_2 = str_2[0, str_2.size-2]

          render :text => "{ \"result\" : [ {
                                \"decision_profile\" : [ {
                                      \"name_decision\" : \"#{@lsd_decision.d_name}\",
                                      \"date\" : \"#{@lsd_decision.d_completedate.to_s[0, 10]}\",
                                      \"description\" : \"#{@lsd_decision.d_objective}\",
                                      \"best_alternative\" : \"#{@bestalternative}\",
                                      \"tools\" : \"#{@lsd_decision.d_selectedtools_text}\"
                                                        } ],
                                \"overall_results\" : [
                                      #{str_2}
                                                       ],
                                \"results_by_alternatives\" : [
                                      #{str_resultsbyalternatives}
                                                          ]
                            } ], \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\", \"status\" : \"200\" }"
      end

    end #end else
  end


  # GET /lsd_decisions/show/decisionsave

  def decisionsave
    @user_login = session[:user_login]
    @decision_name = session[:user_decisionName]
    @decision_id = params[:d] || session[:user_decision] # Get from params first
    
    unless @decision_id.present?
      flash[:error] = "Decision ID is missing"
      redirect_back(fallback_location: lsd_decisions_path) and return
    end
  
    begin
      @lsd_decision = LsdDecision.find(@decision_id)
    rescue ActiveRecord::RecordNotFound
      flash[:error] = "Decision not found"
      redirect_back(fallback_location: lsd_decisions_path) and return
    end
  
    @simonBubbleSays = I18n.t("section.SimonBubble.decision_save")
    @locale = session[:locale]
    
    # Rest of your existing code...
    @hidden_tools = {}
    LsdDecision.hide_tools(@decision_id, @hidden_tools)
           
    @selected_save_decision = 1
    @back_url = decision_help_advice_simon_path(@lsd_decision)
    
    @breadcrumb = view_context.safe_join([
      view_context.link_to(t('Breadcrumbs.my_decisions'), lsd_decisions_path),
      view_context.image_tag('arrow.gif', alt: '..', width: 6, height: 9),
      view_context.link_to(@lsd_decision.d_name, '#'),
      view_context.image_tag('arrow.gif', alt: '..', width: 5, height: 9),
      view_context.link_to(t('Breadcrumbs.decision_share'), '#')
    ], ' ')
  end
  
  # def update
  #   @lsd_decision = LsdDecision.find(params[:id])
    
  #   if @lsd_decision.update(decision_params)
  #     redirect_to decisionsave_lsd_decision_path(@lsd_decision), notice: 'Decision saved successfully'
  #   else
  #     render :decisionsave
  #   end
  # end

  def decisionoutcome
    @decision_id = session[:user_decision]
    @user_login = session[:user_login]
    @decision_name = session[:user_decisionName]
    @decisionId = session[:user_decision]
    @simonBubbleSays = "Simonites in similar situations can learn from your experience if you score your decision. It doesn’t help to share what choice you made if you don’t share how you felt about the result."
    @jQuery = "edit_lsd_decision_#{@decisionId}"
    
    @lsd_decision = LsdDecision.find(@decisionId)
    
    #verify if life profile has data for using the life match tool
    @hidden_tools = Hash.new
    LsdDecision.hide_tools(@decisionId, @hidden_tools)            
    
    @breadcrumb = helpers.safe_join([
      view_context.link_to(t("Breadcrumbs.my_decisions"), lsd_decisions_path),
      view_context.image_tag("arrow.gif", alt: "..", width: 5, height: 9),
      view_context.link_to(@lsd_decision.d_name, "#"),
      view_context.image_tag("arrow.gif", alt: "..", width: 5, height: 9),
      view_context.link_to(t("Breadcrumbs.decision_outcome"), "#")
    ], " ")
    
                  
  end

  def breadcrumb_for_decision(decisions_text, profile_text)
    "<a href=\"#{lsd_decisions_path}\">#{decisions_text}</a><img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" />
     <a href=\"#\">#{profile_text}</a>"
  end
  # end /lsd_decisions/new

  # GET /lsd_decisions/new/tools
  def tools
    @lsd_decision = LsdDecision.find(session[:user_decision])
    @user_login = session[:user_login]
    @decision_id = session[:user_decision]
    @decision_name = session[:user_decisionName]

    # Verify if the life profile has data for using the life match tool
    @disable_lifematch = ""
    @hidden_tools = {}
    LsdDecision.verifyLifematch(@decision_id, @hidden_tools, session[:user_id])

    @lifematch_user_message = ""
    @recommended_tool = {}
    if @hidden_tools["hide_lifematch"] == 1
      # Life profile does not have information
      @lifematch_user_message = t("section.Select_Tool.hlp_inbox_lifematch_message")
      @disable_lifematch = "disabled"
      @recommended_tool["bubble"] = I18n.t("section.SimonBubble.decisiontool")
      if @lsd_decision.d_importance.to_s == "opt_importance_somewhat_important"
        @recommended_tool["tool"] = [ "pointsofview" ]
      end
    else
      LsdDecision.simonBubble(session[:user_id], @lsd_decision.d_importance.to_s, @recommended_tool)
    end

    @simonBubbleSays = @recommended_tool["bubble"]

    @breadcrumb = view_context.safe_join([
      view_context.link_to(t("Breadcrumbs.my_decisions"), lsd_decisions_path),
      view_context.tag.img(src: view_context.image_path("arrow.gif"), alt: "..", width: 5, height: 9),
      view_context.link_to(t("Breadcrumbs.decision_profile"), edit_lsd_decision_path(@decision_id)),
      view_context.tag.img(src: view_context.image_path("arrow.gif"), alt: "..", width: 5, height: 9),
      view_context.link_to(t("Breadcrumbs.decision_tools"), "#")
    ], " ".html_safe)

    # Parse selected tools if available
    @tools = @lsd_decision.d_selectedtools_text&.split(",") || []

    @back_url = "#{lsd_decisions_path}/#{@decision_id}/edit"
    @selected_select_tools = 1

    # Retain alternatives from tools when navigating back
    LsdDecisionalternative.set_alter(params[:val1])

    respond_to do |format|
      format.html # tools.html.erb
    end
  end


  def breadcrumb_for_tools(decisions_text, profile_text, tools_text)
    "<a href=\"#{lsd_decisions_path}\">#{decisions_text}</a><img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" />
     <a href=\"#{edit_lsd_decision_path(@decision_id)}\">#{profile_text}</a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" />
     <a href=\"#\">#{tools_text}</a>"
  end
  # end tools method/lsd_decisions/new/tools

  # GET /lsd_decisions/1/edit
  def edit
    @lsd_decision = LsdDecision.find(session[:user_decision])
    @lsd_checklists = LsdChecklist.list_all(I18n.locale)
    @user_login = session[:user_login]
    @decision_name = session[:user_decisionName]
    @decision_id = session[:user_decision]

    @back_url = lsd_decisions_path
    @selected_decision_profile = 1
    @jquery = "edit_lsd_decision_#{session[:user_decision]}"

    @breadcrumb = (
      view_context.link_to(t("Breadcrumbs.my_decisions"), lsd_decisions_path) +
      view_context.tag.img(src: view_context.image_path("arrow.gif"), alt: "..", width: 5, height: 9) +
      view_context.link_to(t("Breadcrumbs.decision_profile"), "#")
    ).html_safe

    # Verify if life profile has data for using the life match tool
    @hidden_tools = {}
    LsdDecision.hide_tools(@decision_id, @hidden_tools)

    @simon_bubble_says = "decisionprofile"
    @decision_profile = "#"
  end


  # POST /lsd_decisions
  # POST /lsd_decisions.xml
  def create
    # Assign user and language based on device type
    if params[:disp].nil? # Web
      verify_authenticity_token
      params[:lsd_decision][:d_language] = I18n.locale
    else # Mobile (iPhone)
      params[:lsd_decision][:lsd_users_id] = params[:sid]
      params[:lsd_decision][:d_language] = params[:locale]
      params[:lsd_decision][:d_iphone] = 1
    end
    
    # Set session language
    session[:user_decisionLanguage] = I18n.locale
    
    # Check if lsd_checklist_id parameter exists and validate it's not blank
    if params[:lsd_decision][:lsd_checklist_id].blank?
      flash[:alert] = "Please, specify the type of the decision."
      redirect_to new_lsd_decision_path and return
    end
    
    # Parse checklist parameters
    checklist_data = params[:lsd_decision][:lsd_checklist_id].to_s.split("||")
    
    # Fix for custom decision name - check for "-1" or "0" as custom identifier
    is_custom_decision = checklist_data[0].to_s == "-1" || checklist_data[0].to_s == "0"
    
    # Validation: Ensure a decision type is selected or a name is provided for custom decisions
    if is_custom_decision && params[:lsd_decision][:d_name].blank?
      flash[:alert] = "Please, specify the type of the decision."
      redirect_to new_lsd_decision_path and return
    end
    
    # Set decision name and session values based on decision type
    if is_custom_decision
      # Custom decision - use the provided name
      session[:user_decisionName] = params[:lsd_decision][:d_name]
      # Set checklist_id to 0 for custom decisions
      params[:lsd_decision][:lsd_checklist_id] = "0"
    else
      # Selected from checklist - validate that we have a valid selection
      if checklist_data[1].blank? || checklist_data[0].to_i <= 0
        flash[:alert] = "Please select a valid Decision type."
        redirect_to new_lsd_decision_path and return
      end
      
      # Use the name from checklist
      params[:lsd_decision][:d_name] = checklist_data[1]
      session[:user_decisionName] = checklist_data[1]
      session[:user_decisionGrydz] = checklist_data[2] || "foo"
      params[:lsd_decision][:lsd_checklist_id] = checklist_data[0]
    end
    
    params[:lsd_decision][:d_completedate] = DateTime.now
    
    # Initialize new decision
    @lsd_decision = LsdDecision.new(lsd_decision_params)
    
    respond_to do |format|
      if @lsd_decision.save
        session[:user_decision] = @lsd_decision.returnLastDecisionId
        if params[:disp] == "iphone"
          LsdDecision.add_tool_off(session[:user_decision])
          LsdLifeprofilehistory.create_history(params[:sid], session[:user_decision])
          LsdDecision.update_comeback("'lsd_decisionalternatives'", session[:user_decision])
          format.json do
            render json: { result: [{ dec_id: session[:user_decision], sid: "#{@cod_verify_iphone}-#{params[:sid]}" }], status: "200" }
          end
        else
          session[:user_decisionNavigation] = Array.new(17, 0)
          session[:user_decisionNavigation][0] = 1
          session[:user_decisionNavigation][1] = 1
          session[:user_decisionNewTools] = Array.new(3, 0)
          LsdLifeprofilehistory.create_history(lsd_decision_params[:lsd_users_id], session[:user_decision])
          LsdDecision.update_comeback("'lsd_decisions'", session[:user_decision])
          if params[:comeback] == "1"
            format.html { redirect_to lsd_decisions_path }
          else
            format.html { redirect_to new_tools_lsd_decisions_path }
          end
        end
      else
        @lsd_checklist = LsdChecklist.list_all(I18n.locale)
        puts @lsd_decision.errors.full_messages.inspect # Add this for debugging
        format.html { render :new }
        format.json { render json: { result: [{ code: "3" }], status: "500" }, status: :internal_server_error }
      end
    end
  end
  
  # PUT /lsd_decisions/1
  def update
    if !params[:disp].nil? && params[:disp].strip != "" && params[:disp] == "iphone"
      # iPhone handling (unchanged)
      @lsd_decision = LsdDecision.find(params[:dec_id])
      
      if !params[:lsd_decision][:d_public].nil? && !params[:lsd_decision][:d_useragree].nil?
        params[:lsd_decision][:d_publisheddate] = Time.now
      end
      if @lsd_decision.update(lsd_decision_params)
        @json_resp = "{ \"result\" : [{ \"dec_id\" : \"#{params[:dec_id]}\", \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\" }], \"status\" : \"200\" }"
      else
        @json_resp = render text: "{\"result\" : [ { \"status\" : \"500\", \"code\" : \"3\" } ] }"
      end
      respond_to do |format|
        format.json { render text: @json_resp }
      end
    else
      # Web handling - fixed version
      verify_authenticity_token if params[:submit_decisiontools].nil?
      handle_tools_update if params[:submit_decisiontools]
      
      @lsd_decision = LsdDecision.find(params[:id])
      
      # Special case for outcome updates
      if params[:lsd_decision][:outcome] == "1" && params[:lsd_decision][:d_outcome].present?
        # Use raw SQL update or direct attribute assignment to update only specific fields
        @lsd_decision.d_outcome = params[:lsd_decision][:d_outcome]
        @lsd_decision.d_comments = params[:lsd_decision][:d_comments] if params[:lsd_decision][:d_comments].present?
        
        if @lsd_decision.save(validate: false)  # Skip validation to avoid null check
          redirect_to lsd_decisions_path
          return
        else
          render action: "edit"
          return
        end
      end
      
      # Rest of the method remains the same
      # Handle checklist/custom decision parameters (similar to create)
      if params[:lsd_decision][:lsd_checklist_id]
        checklist_data = params[:lsd_decision][:lsd_checklist_id].split("||")
        
        if checklist_data[0] == "-1" || checklist_data[0] == "0" # Custom decision
          # Add validation for blank custom decision name
          if params[:lsd_decision][:d_name].blank?
            flash[:alert] = "Please, specify the type of the decision."
            return redirect_to edit_lsd_decision_path(params[:id])
          end
          
          params[:lsd_decision][:d_name] = params[:lsd_decision][:d_name].presence || @lsd_decision.d_name
          params[:lsd_decision][:lsd_checklist_id] = "0"
          session[:user_decisionName] = params[:lsd_decision][:d_name]
        else # From checklist
          params[:lsd_decision][:d_name] = checklist_data[1]
          session[:user_decisionName] = checklist_data[1]
          session[:user_decisionGrydz] = checklist_data[2] || "foo"
          params[:lsd_decision][:lsd_checklist_id] = checklist_data[0]
        end
      end
      
      # Handle save and share
      if !params[:save_decision].nil? && params[:save_decision].to_s == "1"
        params[:lsd_decision][:d_publisheddate] = params[:lsd_decision][:d_public].to_s == "1" ? DateTime.now.to_s : ""
      end
      
      respond_to do |format|
        # comes from save and share
        if !params[:save_decision].nil? && params[:save_decision].to_s=="1"
          if params[:lsd_decision][:d_public].to_s=="1"
            params[:lsd_decision][:d_publisheddate]="'#{DateTime.now}'"
          else
            params[:lsd_decision][:d_publisheddate]="''"
          end
        end
  
        if (!params[:save_decision].nil? && params[:save_decision].to_s=="1") || (!params[:outcome].nil? && params[:outcome]=="1") || session[:user_decisionNavigation][11] == 0
          # the decision table could be updated
          lsd_decision_params[:d_selectedtools] = lsd_decision_params[:d_selectedtools].to_s.gsub(/^'|'$/, "").strip
          if @lsd_decision.update(lsd_decision_params)
            if !params[:outcome].nil? && params[:outcome]=="1"
              format.html { redirect_to lsd_decisions_path }
            else
              if params[:comeback].to_s == "1"
                LsdDecision.update_comeback("'lsd_decisions'", session[:user_decision])
                format.html { redirect_to lsd_decisions_path }
              else
                if !params[:save_decision].nil? && params[:save_decision].to_s=="1"
                  if params[:chk].to_i>0
                    format.html { redirect_to lsd_decisions_path+"/show/decisionresources?chk="+params[:chk] }
                  else
                    if !params[:render].nil? && params[:render].to_i == 1
                      format.html { render text: "success from ajax" }
                    else
                      format.html { redirect_to lsd_decisions_path }
                    end
                  end
                else
                  session[:user_decisionName] = params[:lsd_decision][:d_name]
                  format.html { redirect_to lsd_decisions_path+"/new/tools" } # the edition is from selecting tools
                end
              end # end save & come back
            end # end update come from outcome and comments
          else
            format.html { render action: "edit" }
          end # end if update
        else # the decision does not come from share or outcome pages and has already an answer
          referer_path = URI(request.referer || "").path
          if referer_path.match?(/^\/lsd_decisions\/\d+\/edit$/)
            format.html { redirect_to lsd_decisions_path }
          end
          if (params[:lsd_decision][:lsd_checklist_id]==@lsd_decision.lsd_checklist_id.to_s || (params[:lsd_decision][:lsd_checklist_id]=="0" && params[:lsd_decision][:d_name]==@lsd_decision.d_name)) && params[:lsd_decision][:d_importance]==@lsd_decision.d_importance.to_s && params[:lsd_decision][:d_objective]==@lsd_decision.d_objective.to_s
            format.html { redirect_to lsd_decisions_path+"/new/tools?#{params[:lsd_decision][:lsd_checklist_id]}==#{@lsd_decision.lsd_checklist_id}&&#{params[:lsd_decision][:d_name]}==#{@lsd_decision.d_name}&&#{params[:lsd_decision][:d_importance]}==#{@lsd_decision.d_importance}&&#{params[:lsd_decision][:d_objective]}==#{@lsd_decision.d_objective}&&Says==#{session[:user_decisionNavigation][11]}" } # the edition is from selecting tools
          else
            format.html { redirect_to duplicatedecision_profile(session[:user_decision], params[:lsd_decision][:lsd_checklist_id], @lsd_decision.lsd_checklist_id, params[:lsd_decision][:d_importance], "#{params[:lsd_decision][:d_name]}", "#{@lsd_decision.d_name}", "#{params[:lsd_decision][:d_objective]}") }
          end
        end
      end
    end
  end

  def tool_update
    handle_tools_update
  end

  # DELETE /lsd_decisions/1
  # DELETE /lsd_decisions/1.xml
  def destroy
    if params[:disp].present? && params[:disp].strip == "iphone"
      @json_result = { result: [{ code: "2" }], status: "500" }.to_json

      if params[:dec_id].present?
        @lsd_decision = LsdDecision.find_by(id: params[:dec_id])

        if @lsd_decision
          @lsd_decision.destroy
          @json_result = { result: [{ dec_id: params[:dec_id], sid: "#{@cod_verify_iphone}-#{params[:sid]}" }], status: "200" }.to_json
        end
      end
    else
      @lsd_decision = LsdDecision.find_by(id: params[:id])

      if @lsd_decision
        @lsd_decision.destroy
      else
        flash[:alert] = "Decision not found."
      end
    end

    respond_to do |format|
      format.html { redirect_to lsd_decisions_url }
      format.json { render plain: @json_result }
    end
  end

  # end destroy method DELETE /lsd_decisions/1

  # COMMENTS DECISIONS
  def commentdecision
    @lsd_decisioncomment = LsdDecisioncomment.new(lsd_decisioncomment_params)
   
    Rails.logger.info "Errors: #{@lsd_decisioncomment.errors.full_messages}" unless @lsd_decisioncomment.valid?
    
    if @lsd_decisioncomment.save
      @lsd_decision = LsdDecision.find_by(id: params[:lsd_decisioncomments][:lsd_decisions_id])
      @owner_decision = LsdUser.find_by(id: @lsd_decision.lsd_users_id)
      
      if @owner_decision
        @login = @owner_decision.login
        @email_send = params[:lsd_decisioncomments][:dc_email]
        @name = params[:lsd_decisioncomments][:dc_name]
        @message = params[:lsd_decisioncomments][:dc_message]
        @id_decision = params[:lsd_decisioncomments][:lsd_decisions_id]
        @name_decision = @lsd_decision.d_name
        string_add = ""
        
        # Notify owner if the comment is not from the owner themselves
        if session[:user_id].to_s != @owner_decision.id.to_s
          # LsdEmailer.send_comment_about_your_decision(@login, @login, t("Emailer.commentaboutyourdecision.txt_commenttitle"), session[:locale], @name, @email_send, @message, @name_decision, @id_decision).deliver_later
        else
          # Mark the comment as owned by the current user
          @lsd_decisioncomment.dc_owner = true
          if @lsd_decisioncomment.save
            string_add = "&nbsp;(#{t('section.Summary_Analytics.txt_comment_owner')})"
            # Send notification to all commenters if reply-all is enabled
            if params[:replyall].to_s == "on"
              emails_comments = LsdDecisioncomment.where(lsd_decisions_id: @id_decision)
                .where.not(dc_email: @login)
                .pluck(:dc_email)
              list_of_emails = emails_comments.join(",")
              LsdEmailer.reply_owner_comment(list_of_emails, t("Emailer.replydecision.txt_commenttitlereply"), @name_decision, @id_decision, session[:locale]).deliver_later
            end
          end
        end
      end
      
      # Flash a success message
      flash[:notice] = "Your comment has been successfully saved."
      
      # Redirect back to the same page where the form was submitted from
      redirect_to request.referer || lsd_decision_path(@id_decision)
    else
      # Handle errors
      flash[:error] = "Failed to save your comment: #{@lsd_decisioncomment.errors.full_messages.join(', ')}"
      redirect_back(fallback_location: lsd_decisions_path)
    end
  end

  def destroycommentdecision
    @lsd_decisioncomment = LsdDecisioncomment.find_by(id: params[:id])

    if @lsd_decisioncomment
      @lsd_decisioncomment.destroy
      flash[:notice] = "Comment deleted successfully."
    else
      flash[:error] = "Comment not found."
    end

    respond_to do |format|
      format.html { redirect_to request.referer || lsd_decision_path(@id_decision)}
    end
  end

  def reportabusecomment
    if LsdEmailer.deliver_reportabusecomment(
         params[:public_name], params[:user_login], params[:decision_id],
         params[:dc_name], params[:dc_email], params[:comment]
       )
      @lsd_decisioncomment = LsdDecisioncomment.find_by(id: params[:id])

      if @lsd_decisioncomment
        @lsd_decisioncomment.update(state: "reported")
      else
        flash[:error] = "Comment not found."
      end
    else
      flash[:error] = "Failed to send abuse report."
    end

    respond_to do |format|
      format.html { render plain: t("section.Summary_Analytics.txt_alert_reportabuse_comment") }
    end
  end


  # LIKES UNLIKES

  def likedecision
    @lsd_decisionlike = LsdDecisionlike.new(like_params)
    @count_likes = LsdDecisionlike.where(lsd_users_id: params[:lsd_decisionlikes][:lsd_users_id], lsd_decisions_id: params[:lsd_decisionlikes][:lsd_decisions_id])

    if @count_likes.empty? || params[:lsd_decisionlikes][:lsd_users_id].to_i == 0
      @lsd_decisionlike.save
      handle_cookie if params[:lsd_decisionlikes][:lsd_users_id].to_i == 0
    else
      @count_likes.first.update(dl_like: params[:lsd_decisionlikes][:dl_like])
    end

    like_resp = case params[:lsd_decisionlikes][:dl_like].to_s
    when "1"
      t("section.Summary_Analytics.txt_decision_like") + "&nbsp;&nbsp;"
    when "2"
      t("section.Summary_Analytics.txt_decision_unlike") + "&nbsp;&nbsp;"
    when "3"
      t("section.Summary_Analytics.txt_decision_notknow") + "&nbsp;&nbsp;"
    else
      ""
    end

    respond_to do |format|
      format.html { render plain: like_resp }
    end
  end

  private

  def process_stripe_return
    return unless params[:paid] == 'true' && params[:session_id].present?

    stripe_sess = Stripe::Checkout::Session.retrieve(params[:session_id])
    user_id     = stripe_sess.metadata['lsd_user_id']
    user        = LsdUser.find_by(id: user_id)
    return unless user

    # Finalize their payment
    payment = user.payments.pending.find_by!(stripe_checkout_session_id: params[:session_id])
    if stripe_sess.payment_status == 'paid'
      payment.update!(
        status:                   'succeeded',
        stripe_payment_intent_id: stripe_sess.payment_intent,
        amount:                   stripe_sess.amount_total,
        currency:                 stripe_sess.currency
      )
      flash[:notice] = "🎉 Payment successful! You’re now on the #{payment.payment_plan.name} plan."
    end

    # Establish their login session
    session[:user_id] = user.id

    # Now redirect to a *fresh* dashboard request, clearing params
    redirect_to lsd_decisions_path and return
    rescue Stripe::InvalidRequestError, ActiveRecord::RecordNotFound
    # ignore bad data
  end

  def set_decision
    @lsd_decision = LsdDecision.find_by(id: params[:decision_id])
  end

  def lsd_decision_params
    params.require(:lsd_decision).permit(
      :lsd_users_id,
      :d_language,
      :d_name,
      :lsd_checklist_id,
      :d_objective,
      :d_importance,
      :d_completedate,
      :d_public,
      :d_publisheddate,
      :d_selectedtools,
      :d_selectedtools_text,
      :d_outcome,
      :d_bestoption,
      :d_bestoption_tie,
      :d_useragree,
      :d_actionplan,
      :d_seccioncomeback,
      :d_seccioncreated,
      :d_newselectedtool,
      :d_factorflag,
      :d_blocked,
      :d_comments,
      :d_iphone
    )
  end

  def redirect_unless_valid_decision
    unless @lsd_decision&.d_public == 1 || params[:preview].present?
      redirect_to pages_helpothers_path
    end
  end

  def setup_decision_details
    @alternatives = LsdDecisionalternative.list_all(@lsd_decision.id)
    @factors = LsdDecisionfactor.list_all(@lsd_decision.id)
    @tools = @lsd_decision.d_selectedtools_text.split(",")

    # Calculate scores and summaries
    setup_scores_and_summaries
  end

  def setup_scores_and_summaries
    @total = {}
    @name = {}
    @alternatives.each { |alt| @total[alt.id] = 0; @name[alt.id] = alt.da_name }

    @factors.each do |factor|
      @total[factor.id] ||= 0
      @name[factor.id] ||= factor.df_name
    end

    # Compute relative percentages
    @min_to_max = @total.sort_by { |_key, value| value }
    highest = @min_to_max.last&.dig(1).to_f || 1
    second_highest = @min_to_max[-2]&.dig(1).to_f || 1
    @percentaje = ((highest / second_highest - 1) * 100).round rescue 0
    @max_bar_size_new = [ highest, 80 ].min
  end

  def setup_personality_details
    @lsd_personality = LsdPersonalitytype.getresume_record(@lsd_decision.lsd_users_id)
    return unless @lsd_personality

    @title_dominant, @title_alternative = generate_personality_details
  end

  def generate_personality_details
    dominant = personality_details(@lsd_personality.pt_dominanttype)
    alternative = personality_details(@lsd_personality.pt_alternativetype)
    [ dominant, alternative ]
  end

  def personality_details(type_key)
    typedetails = {
      "chk_monkey" => %w[hlp_monkey_imaginative hlp_monkey_creative],
      "chk_squirrel" => %w[hlp_squirrel_careful hlp_squirrel_controlled]
      # Add other personality types here
    }
    details = typedetails[type_key.to_s] || []
    details.map { |detail| I18n.t("section.Personality.#{detail}") }.join("<br />")
  end

  def setup_comments
    if LsdDecisioncomment.respond_to?(:active)
      @lsd_decision_comments = LsdDecisioncomment.active.where(lsd_decisions_id: params[:decision_id]).order(dc_creationdate: :desc)
    else
      @lsd_decision_comments = LsdDecisioncomment.where(lsd_decisions_id: params[:decision_id]).order(dc_creationdate: :desc)
    end

    @comments = @lsd_decision_comments.exists?
    @total_comments = @lsd_decision_comments.count
  end


  def generate_breadcrumb
    help_link = view_context.link_to(t("Breadcrumbs.page_helpothers"), online_simon_community_decisions_path)
    decision_link = t("Breadcrumbs.decision_summary")
    "#{help_link} <img src='/images/arrow.gif' alt='..' width='5' height='9' /> #{decision_link}".html_safe
  end


  def formatted_decision_date
    date = @lsd_decision.d_creationdate
    month_names = I18n.t("date.month_names")
    day_suffix = day_suffix_for(date.day)
    "#{month_names[date.month]} #{date.day}#{day_suffix} - #{date.year}"
  end

  def day_suffix_for(day)
    return "th" if (11..13).include?(day % 100)

    case day % 10
    when 1 then "st"
    when 2 then "nd"
    when 3 then "rd"
    else "th"
    end
  end

  def set_user_data
    @user_login = session[:user_login]
    @decisionId = session[:user_decision]
  end

  def set_hidden_tools
    @hidden_tools = {
      "hide_scores" => 0,
      "hide_lifematch" => 0,
      "hide_pointofview" => 0
    }
  end

  def set_breadcrumb
    @breadcrumb = "<a href=\"#{lsd_decisions_path}\"> #{t 'Breadcrumbs.my_decisions'}</a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" />" +
                  " <a href=\"#\"> #{t 'Breadcrumbs.recommendsimon'}</a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" />"
  end

  def store_decision_params
    session[:user_decision] = params[:d]
    session[:user_decisionName] = params[:n]
    session[:user_decisionLanguage] = params[:dlang]
  end

  def process_decision_tools_and_sections
    section_data = LsdDecision.decisionSectionCreated_and_newtools(session[:user_decision])
    session[:user_decisionNewTools] = section_data["d_newselectedtool"].split(";").map(&:to_i)
    session[:user_decisionNavigation] ||= []  # Ensure it's initialized as an array

    section_data["d_seccioncreated"].split(";").each_with_index do |section, index|
      session[:user_decisionNavigation][index] = section.to_i
    end
  end

  def handle_external_resources
    external_resources = LsdDecision.decision_checklist_extern_resources(session[:user_decision])
    session[:user_decisionGrydz] = external_resources.grydz_script if external_resources.present?
  end

  def handle_redirect_logic
    if params[:ap] == "true"
      redirect_to params[:cb]
    elsif params[:bd] == "true"
      handle_blocked_decision
    else
      handle_standard_redirect
    end
  end

  def handle_blocked_decision
    if params[:bo].to_i > 0
      handle_finished_decision
    else
      handle_reactivate_decision
    end
  end

  def handle_finished_decision
    if params[:c] == "1" # Copy blocked and finished decision
      redirect_to duplicatedecision_complete(session[:user_decision], session[:user_decisionNavigation][3])
    else
      redirect_to lsd_decisions_path + "/show/decisionsummary"
    end
  end

  def handle_reactivate_decision
    if LsdDecision.verifyLifeMatch_data(session[:user_decision]) == 0
      redirect_to lsd_decisions_path + "/show/activatedecision?foo=1"  # Reactivate decision
    else
      redirect_to lsd_decisions_path + "/show/decisionprocess"
    end
  end

  def handle_standard_redirect
    @lsd_decisionscorefactor = LsdDecisionscorefactor.list_all(session[:user_decision])
    @lsd_decisionmatchgoal = LsdDecisionmatchgoal.list_all(session[:user_decision])
    @lsd_decisionmatchsituation = LsdDecisionmatchsituation.list_all(session[:user_decision])
    if params[:fflag] == "1"
      session[:factorflag] = 1
      redirect_to lsd_decisionscorefactors_path + "/" + @lsd_decisionscorefactor[0][:lsd_decisionalternatives_id].to_s + "/edit"
    else
      redirect_based_on_cb
    end
  end

  def redirect_based_on_cb
    case params[:cb]
    when "lsd_decisions"
      redirect_to lsd_decisions_path + "/" + session[:user_decision] + "/edit"
    when "lsd_decisionalternatives"
      redirect_to lsd_decisionalternatives_path + "/" + session[:user_decision] + "/edit"
    when "lsd_decisionfactors"
      redirect_to lsd_decisionfactors_path + "/" + session[:user_decision] + "/edit"
    when "lsd_decisionscorefactors"
      redirect_to lsd_decisionscorefactors_path + "/" + @lsd_decisionscorefactor[0][:lsd_decisionalternatives_id].to_s + "/edit"
    when "lsd_decisionmatchgoals"
      redirect_to lsd_decisionmatchgoals_path + "/" + @lsd_decisionmatchgoal[0][:lsd_goals_id].to_s + "/edit"
    when "lsd_decisionmatchsituations"
      redirect_to lsd_decisionmatchsituations_path + "/" + @lsd_decisionmatchsituation[0][:lsd_currentsituations_id].to_s + "/edit"
    when "lsd_decisionmatchpersonalities"
      redirect_to lsd_decisionmatchpersonalities_path + "/" + session[:user_decision].to_s + "/edit"
    when "lsd_decisionmatchactivities"
      redirect_to lsd_decisionmatchactivities_path + "/" + session[:user_decision].to_s + "/edit"
    when "lsd_decisionpointofviews"
      redirect_to lsd_decisionpointofviews_path + "/" + session[:user_decision].to_s + "/edit"
    else
        redirect_to "/" + params[:cb].sub(/\A\//, "")
    end
  end

  def set_session_variables
    @user_login = session[:user_login]
    @decisionName = session[:user_decisionName]
    @decisionId = session[:user_decision]
  end

  def load_decision_data
    @lsd_decision = LsdDecision.decisionresume(@decisionId)
    @alternatives = LsdDecisionalternative.list_all(@decisionId)
    @factors = LsdDecisionfactor.list_all(@decisionId)
    @lsd_personality = LsdPersonalitytype.getresume_record(session[:user_id])
  end

  def load_personality_data
    return if @lsd_personality.nil?

    typedetails = {
      "chk_monkey" => [ "hlp_monkey_imaginative", "hlp_monkey_creative", "hlp_monkey_crafter", "hlp_monkey_performer", "hlp_monkey_composer", "hlp_monkey_independent", "hlp_monkey_inventive", "hlp_monkey_intuitive", "hlp_monkey_inspired", "hlp_monkey_productive" ],
      "chk_squirrel" => [ "hlp_squirrel_careful", "hlp_squirrel_controlled", "hlp_squirrel_conscientious", "hlp_squirrel_disciplined", "hlp_squirrel_pragmatic", "hlp_squirrel_orderly", "hlp_squirrel_cautious", "hlp_squirrel_structured", "hlp_squirrel_reliable", "hlp_squirrel_perfectionist" ],
      "chk_elephant" => [ "hlp_elephant_analytical", "hlp_elephant_methodical", "hlp_elephant_practical", "hlp_elephant_scientific", "hlp_elephant_inventor", "hlp_elephant_critical_thinker", "hlp_elephant_rational", "hlp_elephant_logical", "hlp_elephant_calculating", "hlp_elephant_consistent" ],
      "chk_lion" => [ "hlp_lion_gregarious", "hlp_lion_impulsive", "hlp_lion_competitive", "hlp_lion_assertive", "hlp_lion_shrewd", "hlp_lion_outgoing", "hlp_lion_ambitious", "hlp_lion_sociable", "hlp_lion_communicative", "hlp_lion_dominant" ],
      "chk_bear" => [ "hlp_bear_respectful", "hlp_bear_selfdirected", "hlp_bear_private", "hlp_bear_stoic", "hlp_bear_solitary", "hlp_bear_thoughtful", "hlp_bear_dependable", "hlp_bear_cooperative", "hlp_bear_solicitous", "hlp_bear_conventional" ],
      "chk_giraffe" => [ "hlp_giraffe_pleasure_seeking", "hlp_giraffe_flexible", "hlp_giraffe_adventurous", "hlp_giraffe_nonconforming", "hlp_giraffe_friendly", "hlp_giraffe_impetuous", "hlp_giraffe_impulsive", "hlp_giraffe_casual", "hlp_giraffe_unconcerned", "hlp_giraffe_relaxed" ]
    }

    @title_domiant = ""
    @title_alternative = ""
    typedetails.each do |key, value|
      if key == @lsd_personality.pt_dominanttype.to_s
        @title_domiant = format_personality_details(value)
      end

      if key == @lsd_personality.pt_alternativetype.to_s
        @title_alternative = format_personality_details(value)
      end
    end
  end

  def format_personality_details(details)
    details.map { |detail| t("section.Personality.#{detail}") }.join("<br />")
  end

  def format_decision_creation_date(date)
    temp = date.to_s(:db).split(" ")
    temp2 = temp[0].split("-")
    monthtemp = t("date.month_names")

    if session[:locale].to_s == "en-US"
      date_suffix = case temp2[2].to_s
      when "01" then "st"
      when "02" then "nd"
      when "03" then "rd"
      else "th"
      end
      "#{monthtemp[temp2[1].to_i]} #{temp2[2]}#{date_suffix} - #{temp2[0]}"
    else
      "#{monthtemp[temp2[1].to_i]} #{temp2[2]} - #{temp2[0]}"
    end
  end

  def set_breadcrumbs
    @breadcrumb = [
      link_to(t("Breadcrumbs.my_decisions"), lsd_decisions_path),
      image_tag("/images/arrow.gif", alt: "..", width: 5, height: 9),
      link_to(t("Breadcrumbs.decision_profile"), edit_lsd_decision_path(session[:user_decision])),
      image_tag("/images/arrow.gif", alt: "..", width: 5, height: 9),
      link_to(t("Breadcrumbs.decision_tools"), lsd_decisions_path + "/new/tools"),
      image_tag("/images/arrow.gif", alt: "..", width: 5, height: 9),
      link_to(t("Breadcrumbs.decision_alternatives"), edit_lsd_decisionalternative_path(session[:user_decision])),
      image_tag("/images/arrow.gif", alt: "..", width: 5, height: 9),
      link_to(t("Breadcrumbs.decision_factors"), edit_lsd_decisionfactor_path(session[:user_decision])),
      image_tag("/images/arrow.gif", alt: "..", width: 5, height: 9),
      t("Breadcrumbs.decision_check")
    ].join(" ").html_safe
  end

  def handle_blocked_decision
    @back_url = lsd_decisions_path
    @next_url = lsd_decisions_path
    @next_section = "My_Decisions.title_my_decisions"
    if @lsd_decision.d_bestoption > 0
      @next_section = "Summary_Analytics.title_summary"
      @next_url = lsd_decisions_path + "/show/decisionsummary"
    end
  end

  def handle_unblocked_decision
    if @hidden_tools["hide_scores"] == 0
      @back_url = session[:user_decisionNavigation][4] == 1 ? lsd_decisionfactors_path("/new/importance") : new_lsd_decisionfactor_path
      @next_section = "Score_Factors.title_score_factors"
      if LsdDecisionscorefactor.count_records(@decisionId) > 0
        @lsd_decisionscorefactor = LsdDecisionscorefactor.list_all(@decisionId)
        @next_url = edit_lsd_decisionscorefactor_path(@lsd_decisionscorefactor[0][:lsd_decisionalternatives_id])
      else
        @next_url = new_lsd_decisionscorefactor_path
      end
    else
      @back_url = new_lsd_decisionalternative_path
      if @hidden_tools["hide_lifematch"] == 0
        handle_life_match_tool
      else
        handle_points_of_view_tool
      end
    end
  end

  def handle_life_match_tool
    @next_section = "Match_Goals.title_match_goals"
    if LsdDecisionmatchgoal.count_records(@decisionId) > 0
      @matchgoals = LsdDecisionmatchgoal.list_all(@decisionId)
      @next_url = edit_lsd_decisionmatchgoal_path(@matchgoals[0][:lsd_goals_id])
    else
      @next_url = new_lsd_decisionmatchgoal_path
    end
  end

  def handle_points_of_view_tool
    @next_section = "Match_Points_of_View.title_match_factspoints"
    if LsdDecisionpointofview.count_records(@decisionId) > 0
      @next_url = edit_lsd_decisionpointofview_path(@decisionId)
    else
      @next_url = new_lsd_decisionpointofview_path
    end
  end

  def web?
    params[:disp].present? && params[:disp].strip != "" && params[:disp] == "iphone" ? false : true
  end

  def set_decision_variables
    @decision_id = params[:dec_id] || session[:user_decision]
    @user_login = session[:user_login]
    @user_public_name = session[:user_publicname]
    @simon_bubble_says = "summary_analytics"
    @locale = session[:locale] || "en-US"
  end

  def set_user_variables
    if web?
      @user_login = ""
      @user_public_name = ""
    end
  end

  def set_locale
    @locale ||= "en-US"
  end

  def set_tools
    @lsd_decision = LsdDecision.decisionresume(@decision_id)
    @alternatives = LsdDecisionalternative.list_all(@decision_id)
    @factors = LsdDecisionfactor.list_all(@decision_id)
    @lsd_personality = LsdPersonalitytype.getresume_record(session[:user_id]) if web?
    @lsd_decisionstyle = LsdDecisionstyle.getdecisionstyle(session[:user_id]) if web?
    @tools = @lsd_decision.d_selectedtools_text.split(",")
  end

  def decision_new_tools_available?
    web? && session[:user_decisionNewTools]&.any? { |tool| tool == 1 }
  end

  def load_decision_summary
    temp = @lsd_decision.d_creationdate.to_s(:db).split(" ")
    temp2 = temp[0].split("-")
    month_names = t("date.month_names")

    @decision_create_date = if @locale == "en-US"
                              formatted_date(temp2, month_names)
    else
                              "#{month_names[temp2[1].to_i]} #{temp2[2]} - #{temp2[0]}"
    end

    prepare_factors_and_alternatives
    retrieve_totals
  end

  def formatted_date(temp2, month_names)
    case temp2[2].to_s
    when "01" then "#{month_names[temp2[1].to_i]} #{temp2[2]}st - #{temp2[0]}"
    when "02" then "#{month_names[temp2[1].to_i]} #{temp2[2]}nd - #{temp2[0]}"
    when "03" then "#{month_names[temp2[1].to_i]} #{temp2[2]}rd - #{temp2[0]}"
    else "#{month_names[temp2[1].to_i]} #{temp2[2]}th - #{temp2[0]}"
    end
  end

  def prepare_factors_and_alternatives
    @total = {}
    @name = {}
    @factors_sort = {}
    @name_factor = {}
    @importance_factor = {}
    @factors_score = {}
    @lifematch = {}
    @pointsofview = {}

    @alternatives.each do |alternative|
      @total[alternative.id.to_s] = 0
      @name[alternative.id.to_s] = alternative.da_name
    end

    actual_factors = []
    @factors.each_with_index do |factor, i|
      @factors_sort[factor.id.to_s] = 0
      @name_factor[factor.id.to_s] = factor.df_name
      @importance_factor[factor.id.to_s] = factor.df_importance
      actual_factors[i] = factor.id
    end

    @hidden_tools = { "hide_scores" => 1, "hide_lifematch" => 1, "hide_pointofview" => 1 }
    @tools = @lsd_decision.d_selectedtools_text.split(",")
    LsdDecision.retrieveTotals(@total, @factors_sort, actual_factors, @importance_factor, @factors_score, @lifematch, @pointsofview, @name, @decision_id, @tools)
  end

  def retrieve_totals
    @min_to_max = @total.sort_by { |k, v| v }
    @percentage = calculate_percentage
    @divided_by = @min_to_max.last[1].zero? ? 1 : @min_to_max.last[1]
    @max_bar_size = 80
    @max_bar_size_new = @min_to_max.last[1] > 80 ? @max_bar_size : @min_to_max.last[1]
  end

  def calculate_percentage
    if @min_to_max.last[1].zero?
      0
    elsif @min_to_max[@min_to_max.size - 2][1].zero?
      100
    else
      (((@min_to_max.last[1].to_f / @min_to_max[@min_to_max.size - 2][1].to_f) - 1) * 100)
    end
  end

  def prepare_resources_and_comments
    @checklist_resources = LsdResource.list_all(@lsd_decision.lsd_checklist_id) if @lsd_decision.lsd_checklist_id.present?
    @commissions_resources = LsdResource.list_allCommissionResources(@lsd_decision.lsd_checklist_id) if @lsd_decision.lsd_checklist_id.present?
    @show_resources = @checklist_resources.present? || @commissions_resources.present?

    @comments = LsdDecisioncomment.where(lsd_decisions_id: @decision_id).order(dc_creationdate: :desc)
    @total_comments = @comments.size
    @likes_decision = LsdDecisionlike.group(:dl_like).where(lsd_decisions_id: @decision_id).count
    @like_this_decision = LsdDecisionlike.where(lsd_decisions_id: @decision_id, lsd_users_id: session[:user_id]).first&.dl_like || 0
  end

  def set_breadcrumb
    @breadcrumb = "<a href=\"#{lsd_decisions_path}\"> #{t('Breadcrumbs.my_decisions')}</a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" />
                   <a href=\"#\">#{@lsd_decision.d_name}</a>  <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" />
                   <a href=\"#\">#{t('Breadcrumbs.decision_summary')}</a>"
  end

  def set_personality_details
    return if @lsd_personality.nil?

    typedetails = {
      "chk_monkey" => [ "hlp_monkey_imaginative", "hlp_monkey_creative", "hlp_monkey_crafter", "hlp_monkey_performer", "hlp_monkey_composer", "hlp_monkey_independent", "hlp_monkey_inventive", "hlp_monkey_intuitive", "hlp_monkey_inspired", "hlp_monkey_productive" ],
      "chk_squirrel" => [ "hlp_squirrel_careful", "hlp_squirrel_controlled", "hlp_squirrel_conscientious", "hlp_squirrel_disciplined", "hlp_squirrel_pragmatic", "hlp_squirrel_orderly", "hlp_squirrel_cautious", "hlp_squirrel_structured", "hlp_squirrel_reliable", "hlp_squirrel_perfectionist" ],
      "chk_elephant" => [ "hlp_elephant_analytical", "hlp_elephant_methodical", "hlp_elephant_practical", "hlp_elephant_scientific", "hlp_elephant_inventor", "hlp_elephant_critical_thinker", "hlp_elephant_rational", "hlp_elephant_logical", "hlp_elephant_calculating", "hlp_elephant_consistent" ],
      "chk_lion" => [ "hlp_lion_gregarious", "hlp_lion_impulsive", "hlp_lion_competitive", "hlp_lion_assertive", "hlp_lion_shrewd", "hlp_lion_outgoing", "hlp_lion_ambitious", "hlp_lion_sociable", "hlp_lion_communicative", "hlp_lion_dominant" ],
      "chk_bear" => [ "hlp_bear_respectful", "hlp_bear_selfdirected", "hlp_bear_private", "hlp_bear_stoic", "hlp_bear_solitary", "hlp_bear_thoughtful", "hlp_bear_dependable", "hlp_bear_cooperative", "hlp_bear_solicitous", "hlp_bear_conventional" ],
      "chk_giraffe" => [ "hlp_giraffe_inspired", "hlp_giraffe_empathetic", "hlp_giraffe_independent", "hlp_giraffe_considerate", "hlp_giraffe_dependent", "hlp_giraffe_accepting", "hlp_giraffe_adventurous", "hlp_giraffe_spontaneous", "hlp_giraffe_sophisticated", "hlp_giraffe_wonderful" ]
    }

    typedetails.each do |type, details|
      check_box(type, details)
    end
  end

  def check_box(type, details)
    @typedetails = ""
    details.each { |name| @typedetails += "#{t(name)}, " }
  end

  def set_decision_variables
    @user_login = session[:user_login]
    @decision_name = session[:user_decisionName]
    @decision_id = session[:user_decision]
    @simon_bubble_says = "decision_save"
    @lsd_decision = LsdDecision.find(@decision_id)
  end

  def set_locale
    @locale = session[:locale]
  end

  def set_tools_and_breadcrumb
    @breadcrumb = breadcrumb_for_decision(@lsd_decision.d_name)
  end

  def breadcrumb_for_decision(name)
    "<a href=\"#{lsd_decisions_path}\">#{t('Breadcrumbs.my_decisions')}</a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"6\" height=\"9\" />
     <a href=\"#\">#{name}</a>  <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" />
     <a href=\"#\">#{t('Breadcrumbs.decision_share')}</a>"
  end

  def set_decision_variables
    @user_login = session[:user_login]
    @decision_name = session[:user_decisionName]
    @decision_id = session[:user_decision]
    @simon_bubble_says = "outcome"
    @jQuery = "edit_lsd_decision_#{@decision_id}"
    @lsd_decision = LsdDecision.find(@decision_id)
  end

  def set_locale
    @locale = session[:locale]
  end

  def set_tools_and_breadcrumb
    @breadcrumb = breadcrumb_for_decision(@lsd_decision.d_name, t("Breadcrumbs.decision_outcome"))
  end

  def breadcrumb_for_decision(name, outcome_text)
    "<a href=\"#{lsd_decisions_path}\">#{t('Breadcrumbs.my_decisions')}</a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" />
     <a href=\"#\">#{name}</a>  <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" />
     <a href=\"#\">#{outcome_text}</a>"
  end

  def decisionresources
    if params[:chk].present? && params[:chk].to_i > 0
      load_resources
    else
      redirect_back(fallback_location: lsd_decisions_path)
    end
  end


  def set_decision_variables
    @user_login = session[:user_login]
    @decision_name = session[:user_decisionName]
    @decision_id = session[:user_decision]
    @simon_bubble_says = "resources"
    @selected_resources = 1
  end

  def set_locale
    @locale = session[:locale]
  end

  def load_resources
    @checklist_resources = LsdResource.list_all(params[:chk])
    @lsd_decision = LsdDecision.find(@decision_id)

    # new jucachap [Commission Resources]
    @commissions_resources = LsdResource.list_allCommissionResources(params[:chk].to_i)
    # end jucachap
  end

  def set_tools_and_breadcrumb
    # verify if life profile has data for using the life match tool
    @hidden_tools = {}
    LsdDecision.hide_tools(@decision_id, @hidden_tools)

    @breadcrumb = breadcrumb_for_decision(@decision_name, t("Breadcrumbs.decision_resources"))
  end

  def breadcrumb_for_decision(name, resources_text)
    "<a href=\"#{lsd_decisions_path}\">#{t('Breadcrumbs.my_decisions')}</a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" />
     <a href=\"#\">#{name}</a>  <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" />
     <a href=\"#\">#{resources_text}</a>"
  end

  def initialize_session_variables
    session[:user_decisionNavigation] ||= Array.new(17)
    session[:user_decisionNewTools] ||= Array.new(3)
  end

  def set_decision
    @lsd_decision = LsdDecision.new
    @user_login = session[:user_login]
    @decision_id = session[:user_decision]
    @selected_decision_profile = 1
    @jQuery = "new_lsd_decision"
  end

  def set_checklist
    @lsd_checklist = LsdChecklist.list_all(session[:locale])
  end

  def set_tools_and_breadcrumb
    @hidden_tools = {
      "hide_scores" => 0,
      "hide_lifematch" => 0,
      "hide_pointofview" => 0
    }
    @simonBubbleSays = "decisionprofile"

    @breadcrumb = breadcrumb_for_decision(t("Breadcrumbs.my_decisions"), t("Breadcrumbs.decision_profile"))
  end

  def set_decision_and_session_variables
    @decision_id = session[:user_decision]
    @lsd_decision = LsdDecision.find(@decision_id)
    @user_login = session[:user_login]
    @decision_name = session[:user_decisionName]
  end

  def set_lifematch_tools
    @hidden_tools = {}
    @lifematch_user_message = ""
    @recommended_tool = {}

    # Verify lifematch tools for the decision
    LsdDecision.verifyLifematch(@decision_id, @hidden_tools, session[:user_id])

    if @hidden_tools["hide_lifematch"] == 1
      @lifematch_user_message = t("section.Select_Tool.hlp_inbox_lifematch_message")
      @disable_lifematch = "disabled"
      @recommended_tool["bubble"] = "decisiontool"
      @recommended_tool["tool"] = [ "pointsofview" ] if @lsd_decision.d_importance.to_s == "opt_importance_somewhat_important"
    else
      LsdDecision.simonBubble(session[:user_id], @lsd_decision.d_importance.to_s, @recommended_tool)
    end
    @simonBubbleSays = @recommended_tool["bubble"]
  end

  def set_breadcrumb
    @breadcrumb = breadcrumb_for_tools(
      t("Breadcrumbs.my_decisions"),
      t("Breadcrumbs.decision_profile"),
      t("Breadcrumbs.decision_tools")
    )
  end

  def set_decision_and_session_variables
    @decision_id = session[:user_decision]
    @lsd_decision = LsdDecision.find(@decision_id)
    @user_login = session[:user_login]
    @decision_name = session[:user_decisionName]
  end

  # def set_lsd_checklist
  #   @lsd_checklist = LsdChecklist.list_all(session[:locale])
  # end

  def set_breadcrumb
    @breadcrumb = breadcrumb_for_edit(
      t("Breadcrumbs.my_decisions"),
      t("Breadcrumbs.decision_profile")
    )
  end

  def breadcrumb_for_edit(decisions_text, profile_text)
    "<a href=\"#{lsd_decisions_path}\">#{decisions_text}</a><img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" />
     <a href=\"#\">#{profile_text}</a>"
  end

  def set_life_match_tools
    @hidden_tools = {}
    LsdDecision.hide_tools(@decision_id, @hidden_tools)
    @simonBubbleSays = "decisionprofile"
  end
  # end edit method/lsd_decisions/1/edit

  def set_user_decision_language
    session[:user_decisionLanguage] = session[:locale]
  end

  def set_decision_params
    if params[:disp].nil?
      assign_web_params
    else
      assign_iphone_params
    end
  end

  def assign_web_params
    params[:lsd_decision][:lsd_users_id] = session[:user_id]
    params[:lsd_decision][:d_language] = session[:locale]
  end

  def assign_iphone_params
    params[:lsd_decision][:lsd_users_id] = params[:sid]
    params[:lsd_decision][:d_language] = params[:locale]
    params[:lsd_decision][:d_iphone] = 1
  end

  # def lsd_decision_params
  #   decision_data = params[:lsd_decision]
  #   decision_data[:lsd_checklist_id], decision_data[:d_name], decision_data[:d_completedate] = process_checklist_id_and_name(decision_data)
  #   decision_data
  # end

  def process_checklist_id_and_name(decision_data)
    checklist_data = decision_data[:lsd_checklist_id].split("||")
    if checklist_data[0] == "0"
      session[:user_decisionName] = decision_data[:d_name]
      [ checklist_data[0], decision_data[:d_name], "'#{DateTime.now}'" ]
    else
      session[:user_decisionName] = checklist_data[1]
      session[:user_decisionGrydz] = checklist_data[2]
      [ checklist_data[0], checklist_data[1], "'#{DateTime.now}'" ]
    end
  end

  def handle_iphone_request
    return unless params[:disp] == "iphone"

    session[:user_decision] = @lsd_decision.returnLastDecisionId
    LsdDecision.add_tool_off(session[:user_decision])
    LsdLifeprofilehistory.create_history(params[:sid], session[:user_decision])
    LsdDecision.update_comeback("'lsd_decisionalternatives'", session[:user_decision])
  end

  def process_successful_creation(format)
    if params[:disp].nil?
      reset_navigation_and_tools
      session[:user_decision] = @lsd_decision.returnLastDecisionId
      LsdLifeprofilehistory.create_history(session[:user_id], session[:user_decision])
      LsdDecision.update_comeback("'lsd_decisions'", session[:user_decision])

      if params[:comeback].to_s == "1"
        format.html { redirect_to lsd_decisions_path }
      else
        format.html { redirect_to "#{lsd_decisions_path}/new/tools" }
      end
    else
      format.json { render json: { result: [ { dec_id: session[:user_decision], sid: "#{@cod_verify_iphone}-#{params[:sid]}" } ], status: "200" } }
    end
  end

  def process_failed_creation(format)
    format.html { render action: "new" }
    format.json { render json: { result: [ { code: "3" } ], status: "500" } }
  end

  def reset_navigation_and_tools
    session[:user_decisionNavigation] = Array.new(15, 0).tap { |nav| nav[0], nav[1] = 1, 1 }
    session[:user_decisionNewTools] = Array.new(3, 0)
  end

  def set_lsd_decision
    @lsd_decision = LsdDecision.find(params[:id] || params[:dec_id])
  end

  def iphone_request?
    params[:disp].present? && params[:disp].strip == "iphone"
  end

  def verify_disp_param
    return if iphone_request?
    # This handles the authenticity token for web submissions
    verify_authenticity_token
  end

  def update_iphone_decision
    if params[:lsd_decision][:d_public].present? && params[:lsd_decision][:d_useragree].present?
      params[:lsd_decision][:d_publisheddate] = Time.now
    end

    if @lsd_decision.update(params[:lsd_decision].permit!)
      @json_resp = {
        result: [ { dec_id: params[:dec_id], sid: "#{@cod_verify_iphone}-#{params[:sid]}" } ],
        status: "200"
      }.to_json
    else
      @json_resp = { result: [ { status: "500", code: "3" } ] }.to_json
    end

    render json: @json_resp
  end

  def handle_tools_update
    selected_tools = params[:lsd_decision]&.dig(:d_selectedtools) || []

    # Validation: Ensure at least one tool is selected
    if selected_tools.blank?
      flash[:alert] = "Please select at least one tool."
      redirect_back(fallback_location: edit_lsd_decision_path(session[:user_decision])) and return
    end

    update_selected_tools(selected_tools)
    update_session_navigation(selected_tools)

    # redirect_to_url = determine_redirect_url(selected_tools) #Should work for edit tools, will fix later
    # handle_redirect(redirect_to_url) || save_and_redirect(selected_tools)
    save_and_redirect(selected_tools)
  end

  def update_selected_tools(selected_tools)
    tools_str = selected_tools.join(",")
    params[:lsd_decision][:d_selectedtools] = "'#{tools_str}'"
    LsdDecision.updateTools(params[:lsd_decision][:d_selectedtools], session[:user_decision])
  end

  def update_session_navigation(selected_tools)
    temp_tools = params[:actualtools].split(",")
    selected_tools.each do |tool|
      if temp_tools.exclude?(tool)
        reset_navigation_for_tool(tool)
      end
    end
  end

  def reset_navigation_for_tool(tool)
    case tool
    when "chk_selectedtools_myscores"
      reset_scores_navigation
    when "chk_selectedtools_mylifematch"
      reset_lifematch_navigation
    when "chk_selectedtools_mypointsofview"
      reset_pointsofview_navigation
    end
  end

  def reset_scores_navigation
    session[:user_decisionNavigation][3] = 0
    session[:user_decisionNavigation][5] = 0
  end

  def reset_lifematch_navigation
    session[:user_decisionNavigation][6..9] = [ 0, 0, 0, 0 ]
  end

  def reset_pointsofview_navigation
    session[:user_decisionNavigation][10] = 0
  end

  def determine_redirect_url(selected_tools)
    if selected_tools.none? { |tool| params[:actualtools].include?(tool) }
      return duplicatedecision(session[:user_decision], params[:lsd_decision][:d_selectedtools], 0)
    end
    nil
  end

  def handle_redirect(redirect_to_url)
    if redirect_to_url
      redirect_to redirect_to_url
    end
  end

  def save_and_redirect(selected_tools)
    blocksave, redirect_to_str = selected_tools.any? { |tool| update_new_tools_for(tool) }

    if blocksave && !redirect_to_str.nil?
      finalize_session_navigation
      LsdDecision.updateDecisionToPrivate(session[:user_decision])
      LsdDecision.updateSectionCreated(session[:user_decisionNavigation], session[:user_decision])
      LsdDecision.updateDecisionNewTools(session[:user_decisionNewTools], session[:user_decision])

      redirect_to redirect_to_str
    else
      session[:user_decisionNavigation][1] = 1
      LsdDecision.updateSectionCreated(session[:user_decisionNavigation], session[:user_decision])
      redirect_to_on_save_decision
    end
  end

  def finalize_session_navigation
    session[:user_decisionNavigation][11..14] = [ 0, 0, 0, 0 ]
  end

  def update_new_tools_for(tool)
    case tool
    when "chk_selectedtools_myscores"
      session[:user_decisionNewTools][0] = 1
      redirect_to_str ||= new_lsd_decisionfactor_path

    when "chk_selectedtools_mylifematch"
      session[:user_decisionNewTools][1] = 1
      if session[:user_decisionNavigation][5] == 1 || session[:user_decisionNavigation][9] == 1
        redirect_to_str ||= new_lsd_decisionmatchgoal_path
      end

    when "chk_selectedtools_mypointsofview"
      session[:user_decisionNewTools][2] = 1
    if session[:user_decisionNavigation][5] == 1 || session[:user_decisionNavigation][8] == 1
      redirect_to_str ||= new_lsd_decisionpointofview_path
    end
    else
      return false
    end
    [ true, redirect_to_str ]
  end

  def redirect_to_on_save_decision
    if params[:comeback].to_s == "1"
      LsdDecision.update_comeback("'lsd_decisions/new/tools'", session[:user_decision])
      redirect_to lsd_decisions_path
    else
      alternative_path = LsdDecisionalternative.count_records(session[:user_decision]).positive? ?
        lsd_decisionalternatives_path + "/#{session[:user_decision]}/edit" :
        lsd_decisionalternatives_path + "/new"
      redirect_to alternative_path
    end
  end

  def lsd_decisioncomment_params
    params.require(:lsd_decisioncomments).permit(:lsd_decisions_id, :dc_email, :dc_name, :dc_message)
  end
  # end commentdecision COMMENTS DECISIONS

  def like_params
    params.require(:lsd_decisionlikes).permit(:lsd_users_id, :lsd_decisions_id, :dl_like)
  end

  def handle_cookie
    cookie_data = "#{params[:lsd_decisionlikes][:lsd_decisions_id]}&#{params[:lsd_decisionlikes][:dl_like]}"
    cookies[:local_like] = if cookies[:local_like].nil?
      cookie_data
    else
      "#{cookies[:local_like]}$#{cookie_data}"
    end
  end

  # duplicate decision form update tools
  def duplicatedecision(decision, tools, existfactors)
    duplicate_decision_data(decision, tools, existfactors)
    create_history
    update_session_data(existfactors)

    edit_lsd_decisionalternative_path(decision)
  end

  def init_navigation_and_tools(decision_id)
    data = LsdDecision.decisionSectionCreated_and_newtools(decision_id)
    session[:user_decisionNewTools]   = data["d_newselectedtool"].split(";").map(&:to_i)
    session[:user_decisionNavigation] = data["d_seccioncreated"].split(";").map(&:to_i)
    ext = LsdDecision.decision_checklist_extern_resources(decision_id)
    session[:user_decisionGrydz] = ext.grydz_script if ext
  end

  def create_history
    LsdLifeprofilehistory.create_history(session[:user_id], session[:user_decision][:id])
  end

  def update_session_data(existfactors)
    session[:user_decisionName] = "COPY-" + session[:user_decisionName]
    session[:user_decisionNavigation] = Array.new(17, 0).tap do |navigation|
      navigation[0..3] = [ 1, 1, 1, existfactors ]
      navigation[4] = 1
    end
    session[:factorflag] = 0 # 1: summary enable
  end

  # duplicate decision form update tools
  # POST /lsd_decisions/:id/duplicate_complete
  def duplicatedecision_complete
    original = LsdDecision.find(params[:id])
    copy     = original.duplicate!

    # now re-initialize your session
    session[:user_decision]       = copy.id
    session[:user_decisionName]   = copy.d_name
    session[:user_decisionNewTools]   = Array.new(3, 1)
    session[:user_decisionNavigation] = [1,1,1, copy.lsd_decisionfactors.count, 1]

    # track history, rename, etc.
    LsdLifeprofilehistory.create_history(session[:user_id], copy.id)

    redirect_to edit_lsd_decisionalternative_path(copy)
                # notice: "Copied decision “#{copy.d_name}”; you’re now working on the clone."
  end

  def update_session_data(existfactors)
    session[:user_decisionNavigation] = Array.new(17, 0).tap do |navigation|
      navigation[0..4] = [ 1, 1, 1, existfactors, 1 ]
    end
    session[:factorflag] = 0 # 1: summary enable
  end

  def update_decision_name
    session[:user_decisionName] = "COPY-" + session[:user_decisionName]
  end


  # duplicate decision form update tools
  def duplicatedecision_profile(decision, checklist_new, checklist_old, importance, name_new, name_old, objective)
    update_decision_name(name_new, name_old)
    if checklist_new.to_s == checklist_old.to_s
      duplicate_decision_profile_plus(decision, importance, objective)
    else
      duplicate_decision_profile_only(decision, checklist_new, importance, objective)
    end
    create_history
    reset_factor_flag

    redirect_to lsd_decisions_path(new_tools_path)
  end

  def update_decision_name(name_new, name_old)
    session[:user_decisionName] = (name_new == name_old) ? "COPY-" + session[:user_decisionName] : name_new
  end

  def duplicate_decision_profile_plus(decision, importance, objective)
    existfactors = session[:user_decisionNavigation][3]
    session[:user_decision] = LsdDecision.duplicatedecision_profile_plus_alternatives(
      decision, importance, session[:user_decisionName], objective, existfactors
    )
    update_navigation(existfactors)
  end

  def duplicate_decision_profile_only(decision, checklist_new, importance, objective)
    session[:user_decision] = LsdDecision.duplicatedecision_profile_only(
      decision, checklist_new, importance, session[:user_decisionName], objective
    )
    update_navigation
  end

  def update_navigation(existfactors = nil)
    session[:user_decisionNavigation] = Array.new(17, 0).tap do |navigation|
      navigation[0..2] = [ 1, 1, 1 ] # decision profile, tools, alternatives
      navigation[3] = existfactors if existfactors # factors (only if provided)
      navigation[4] = 1 # decision process
    end
  end

  def reset_factor_flag
    session[:factorflag] = 0 # 1: summary enable
  end
end # end controller
