class PagesController < ApplicationController
  protect_from_forgery only: [ :reportabuse, :contactusemail ]
  before_action :set_images_lang
  # GET request
  def index
    @images_lang = I18n.locale
    @homepage = 1
    @simon_message = LsdSimonmessage.get_home_message(I18n.locale)
    @public_decisions = LsdDecision.publicDecisions_homepage(@images_lang)
    @decision_id = session[:user_decision]

    @lsd_decision = LsdDecision.decisionresume(@decision_id) if @decision_id.present?

    # Load alternatives if decision exists
    if @lsd_decision
      @name = LsdDecisionalternative.where(lsd_decisions_id: @lsd_decision.id)
                                  .pluck(:id, :da_name)
                                  .to_h
      Rails.logger.info "Alternatives loaded: #{@name.inspect}"
    else
      @name = {}
    end

    set_decision_stats(@public_decisions)

    # # Retrieve random decisions for the homepage
    set_random_public_decisions(@public_decisions)

    # Retrieve checklists and testimonials
    @check_names = set_check_names
    @checklists = LsdDecision.mostselectedchecklists(@images_lang)
    @testimonial = LsdTestimonial.hometestimonial(@images_lang)
    @press = LsdPress.homepress

    # Total decisions made
    set_total_decisions

    # Facebook app logic
    @facebook_app = params[:facebook_app] == "facebook" ? 1 : nil

    @meta_description = "Let Simon Decide is a decision making site that gives advice to help you decide what option you should choose."
  end

  # GET request
  def helpothers
    @decision_id = session[:user_decision]
    @lsd_decision = LsdDecision.decisionresume(@decision_id) if @decision_id.present?

    # Load alternatives if decision exists
    if @lsd_decision
      @name = LsdDecisionalternative.where(lsd_decisions_id: @lsd_decision.id)
                                  .pluck(:id, :da_name)
                                  .to_h
      Rails.logger.info "Alternatives loaded: #{@name.inspect}"
    else
      @name = {}
    end

    decisionsLocale = (!params[:lang].nil? && params[:lang].strip!="" && (LOCALES_AVAILABLE.include?("#{params[:lang]}"))) ? params[:lang] : I18n.locale
    @public_decisions = LsdDecision.publicDecisions_homepage(@images_lang)

    # Get totals of decisions, alternatives, and factors taken to date
    @total_decisions = LsdDecision.total_decisions_homepage.total.to_s
    @total_decisions = format_number(@total_decisions)
    @total_factors = LsdFactorlist.get_total_factors_used.to_s
    @total_factors = format_number(@total_factors)
    @total_alternatives = LsdDecisionalternative.get_total_alternatives_used.to_s
    @total_alternatives = format_number(@total_alternatives)

    @var_sdt = params[:sdt]
    @decisiontypesearch = params[:sdt].presence || ""
    @tmp_id_decision = params[:pdid].presence || ""

    # First, build base conditions without applying them yet
    base_conditions = { d_public: true }
    base_conditions[:lsd_checklist_id] = @decisiontypesearch if @decisiontypesearch.present?

    # First, check if we have a pdid and if it exists
    if @tmp_id_decision.present?
      # Check if the specific decision exists
      decision = LsdDecision.find_by(id: @tmp_id_decision.to_i)

      if !decision
        Rails.logger.info "Decision with ID #{@tmp_id_decision} not found"
        # If not found, clear the pdid to avoid filtering by it
        @tmp_id_decision = ""
      else
        Rails.logger.info "Decision with ID #{@tmp_id_decision} found"
        Rails.logger.info "Decision has checklist_id: #{decision.lsd_checklist_id}"

        # Get all decisions with the same checklist_id as this specific decision
        if decision.lsd_checklist_id && decision.lsd_checklist_id != 0
          @decisiontypesearch = decision.lsd_checklist_id.to_s
          base_conditions[:lsd_checklist_id] = decision.lsd_checklist_id
          Rails.logger.info "Setting decisiontypesearch to: #{@decisiontypesearch} based on found decision"
        else
          Rails.logger.warn "Decision with ID #{@tmp_id_decision} has invalid checklist_id: #{decision.lsd_checklist_id}"
          # Just show the specific decision if checklist_id is invalid
          base_conditions = { id: @tmp_id_decision.to_i }
        end
      end
    end

    # Now build the query with proper conditions
    @lsd_publicdecisions = LsdDecision.joins("LEFT JOIN lsd_userprofiles ON lsd_decisions.lsd_users_id = lsd_userprofiles.id")
                                .where(base_conditions)
                                .where.not(lsd_checklist_id: 0) unless base_conditions[:id] # Skip this for single decision lookup

    # Add the select clause and order after the conditions
    @lsd_publicdecisions = @lsd_publicdecisions.select("lsd_decisions.*, lsd_userprofiles.up_publicname")
                                               .order(d_publisheddate: :desc)

    # Add debug logging to check the actual SQL query
    begin
      Rails.logger.info "SQL Query: #{@lsd_publicdecisions.to_sql}"
    rescue => e
      Rails.logger.error "Could not generate SQL: #{e.message}"
    end

    # Safely count results with a separate query
    begin
      # Clone the query but select only the ID for counting
      count_query = @lsd_publicdecisions.except(:select).select("lsd_decisions.id")
      total_count = count_query.count
      Rails.logger.info "Total matching records: #{total_count}"
    rescue => e
      Rails.logger.error "Could not count records: #{e.message}"
      total_count = 0
    end

    # Use proper paginate with more defensive approach
    if total_count > 0
      @lsd_publicdecisions = @lsd_publicdecisions.paginate(page: params[:page], per_page: 20)
    else
      Rails.logger.info "No records found for the current filter"
      # If we were looking for a specific decision or decision type but couldn't retrieve it,
      # fall back to showing all public decisions
      if @tmp_id_decision.present? || @decisiontypesearch.present?
        if @tmp_id_decision.present?
          Rails.logger.info "Falling back to unfiltered public results as pdid #{@tmp_id_decision} returned no results"
        else
          Rails.logger.info "Falling back to unfiltered public results as sdt #{@decisiontypesearch} returned no results"
        end

        @tmp_id_decision = ""
        @decisiontypesearch = ""

        # Build a fresh query for fallback
        @lsd_publicdecisions = LsdDecision.joins("LEFT JOIN lsd_userprofiles ON lsd_decisions.lsd_users_id = lsd_userprofiles.id")
                                      .where(d_public: true)
                                      .where.not(lsd_checklist_id: 0)
                                      .select("lsd_decisions.*, lsd_userprofiles.up_publicname")
                                      .order(d_publisheddate: :desc)
                                      .paginate(page: params[:page], per_page: 20)
      else
        @lsd_publicdecisions = @lsd_publicdecisions.paginate(page: params[:page], per_page: 20)
      end
    end

    # Load decision types
    @decisionTypes = LsdDecision.decisionDecitionTypes(decisionsLocale)

    # Initialize likes and comments arrays
    @totallikesbypublicdecision = []
    @totalcommentsbypublicdecision = []
    @lsd_publicdecisions.each_with_index do |publicdecision, i|
      likes = LsdDecisionlike.where(lsd_decisions_id: publicdecision.id).count
      comments = LsdDecisioncomment.where(lsd_decisions_id: publicdecision.id, state: "active").count
      @totallikesbypublicdecision[i] = likes
      @totalcommentsbypublicdecision[i] = comments
    end

    # Load checklist names
    all_check_list = LsdChecklist.list_all(I18n.locale)
    @check_names = Array.new()
    all_check_list.each do |check_list|
      @check_names[check_list.id] = check_list.locale.strip.gsub(/\s/, "-").gsub(/[^\w-]/, "").downcase
    end

    # Rest of your view setup remains the same...
    @simonBubbleSays =  I18n.t("section.SimonBubble.helpothers")
    @other_locales = LOCALES_AVAILABLE.clone().delete("#{decisionsLocale}")
    @breadcrumb = helpers.safe_join([ view_context.link_to(t("Breadcrumbs.page_helpothers"), "#") ], " ")
    @images_lang = I18n.locale
    @abuseemailOk = (!flash[:emailok].nil?)? 1 : 0
    flash[:emailok] = nil
    @page_title = "Get advice from seeing how Simon's users decide."
    @meta_description = "For advice and help deciding what you should choose, look at how other users have decided."
  end


  # GET request
  def checklists

    checklists = LsdChecklist.list_all(I18n.locale)
    @lsd_checklists = LsdChecklist.includes(:decision_category).where(state: 1)
    @categories = LsdDecisionCategory.where(id: @lsd_checklists.map(&:decision_category_id).uniq).order(:id)
    @checklists_by_category = @lsd_checklists.group_by(&:decision_category_id)
    ids = checklists.map(&:id)

    # 2. Batch-load both translations (english & spanish) in one query
    translations_map = LsdChecklistTranslation
      .where(id: ids)
      .pluck(:id, :"en-US", :"es-MX")
      .each_with_object({}) { |(id, en, es), h| h[id] = { english: en, spanish: es } }

    # 3. Batch-compute counts for all names in one GROUP query
    names_list = translations_map.values.flat_map { |t| [t[:english], t[:spanish]] }
    raw_counts = LsdDecision
      .where(d_name: names_list)
      .group(:d_name)
      .count

    # 4. Batch-load “first decision” (pdid) for each checklist_id
    pdid_map = LsdDecision
      .where(lsd_checklist_id: ids)
      .group_by(&:lsd_checklist_id)
      .transform_values(&:first)

    # 5. Build your array without any N+1
    @lsd_checklists = checklists.map do |chk|
      names  = translations_map[chk.id] || {}
      total  = [ raw_counts[names[:english]].to_i,
                raw_counts[names[:spanish]].to_i ].sum
      pdid   = pdid_map[chk.id]

      chk.to_h.merge(count: total, pdid: pdid)
    end

    @total_decisions    = format_number(LsdDecision.total_decisions_homepage.total.to_s)
    @total_factors      = format_number(LsdFactorlist.get_total_factors_used.to_s)
    @total_alternatives = format_number(LsdDecisionalternative.get_total_alternatives_used.to_s)

    @breadcrumb     = "<a href=\"#\">#{t('Breadcrumbs.page_checklists')}</a>".html_safe
    @useremail      = session[:user_login]
    @images_lang    = I18n.locale
    @suggestOk      = flash.delete(:emailok) ? 1 : 0
    @page_title     = "Expert decision checklists and advice you should consider when trying to decide."
    @meta_description = "Get advice from lists of important factors and alternatives you should review in order to decide on your best option."
  end

  # GET request
  def resources
    @lsd_resources = LsdResource.list_allResourcesByChecklist(I18n.locale)
    @funresources = LsdResource.list_allFunResources

    set_resource_meta
  end

 # GET request
 def simonspoll
  # Use params[:lang] ONLY for comment filtering (no I18n.locale fallback)
  @current_locale = params[:lang] || "en-US"  # Default to 'en-US' if no param
  @lsd_simoncomments = LsdSimoncomment.where(locale: @current_locale)
                                     .order(sc_creationdate: :desc)
  @other_locales = [ "en-US", "es-MX" ]  # Hardcode or fetch from DB
  @comments = @lsd_simoncomments.present?
  set_poll_meta
end

  def othersimonities
    @lsd_testimonials = LsdTestimonial.all
    set_breadcrumb("othersimonities")
    set_page_title("User Reviews of Decision Making Tools")
  end

  def about
    @simonBubbleSays = "You didn’t think I was working alone, did you?"
    set_breadcrumb("about")
    set_page_title("Team of experts who decide to give decision help, tips, and advice.")
    @meta_description = "Decision making experts who give advice to help you figure out how you should decide."
  end

  # GET request: Contact Us
  def contactus
    set_breadcrumb("contactus")
    set_page_title("How should you contact the decision making team with questions and advice?")
    @meta_description = "Here is how to contact Simon with questions and advice should you decide you have something to say."
    @contact_ok = flash[:emailok].present? ? 1 : 0
    flash[:emailok] = nil
  end

  # GET request: Privacy
  def privacy
    @simonBubbleSays =  I18n.t("section.SimonBubble.privacy")
    set_breadcrumb("privacy")
    set_page_title("Let Simon Decide respects the privacy of your account information and how you decide.")
    @meta_description = "Users should feel confident that Let Simon Decide chooses to protect the privacy of community members and their decisions."
    @hide_template_header = params[:reg] == "1" ? 1 : 0
  end

  # GET request: Promise
  def promise
    @simonBubbleSays = I18n.t("section.SimonBubble.promise")
    set_breadcrumb("promise")
    set_page_title("Decision making advice to help you decide")
    @meta_description = "Why you should use Let Simon Decide for advice to make the right decision."
  end

  def blog
    @simonBubbleSays = "To decide on your best option, my advice is to use my favorite ingredients: simplicity, facts, feelings, and sharing."
    @breadcrumb = "<a href=\"#\"> #{t 'Breadcrumbs.blog'}</a>".html_safe
    @meta_description = "Why you should use Let Simon Decide for advice to make the right decision."
  end

  # GET request: Simon Rules
  def simonrules
    @simonBubbleSays = I18n.t("section.SimonBubble.simonrules")
    set_breadcrumb("rules")
    set_page_title("Decision making rules you should follow on Let Simon Decide.")
    @meta_description = "Rules users should follow if they decide to use decision making tools and advice."
  end

  # GET request: Terms
  def terms
    set_breadcrumb("terms")
    set_page_title("Terms of use for users who decide to use Let Simon Decide decision tools and advice.")
    @meta_description = "Users should understand these terms of use when using Let Simon Decide to get advice and make decisions on an alternative."
    @hide_template_header = params[:reg] == "1" ? 1 : 0
  end

  def show
    # This will render app/views/pages/show.html.erb by default
    # Or you can render a specific template:
    render template: "pages/#{params[:id]}"
  end
  # GET request: Calculates Result
  def calculatesresult
    @hide_template_header = 1
  end

  # GET request: Features
  def features
    set_breadcrumb("features")
    set_page_title("Decision process gives help and advice that makes it easy to decide.")
    @meta_description = "Decision tool features that give advice and help you figure out how you should decide."
  end

  # GET request: Press
  def press
    set_breadcrumb("press")
    @lsd_press = LsdPress.all
  end

  #-------------------------------------------------------------
  # Sending emails from users to support@letsimondecide.com
  #-------------------------------------------------------------

  def suggestdecision
    LsdEmailer.suggestdecision(params[:decisionname], params[:decisionobjective], params[:useremail], params[:flag], "Sugerencia de decision para SIMON", session[:locale]).deliver_now
    flash[:notice] = "Email sent successfully"
    redirect_to checklists_pages_path
  end

  def contactusemail
    LsdEmailer.contactus(params[:name], params[:email], params[:subject], params[:message], t("pages.ContactUs.txt_email_subject"), session[:locale]).deliver_now
    flash[:emailok] = 1
    redirect_to contactus_pages_path
  end

  def reportabuse
    user = session[:user_login].presence || "anonymous"
    subject = "Report Abuse - Let Simon Decide"
    LsdEmailer.reportabuse(user, subject, params[:message]).deliver_now
    flash[:emailok] = 1
    redirect_to helpothers_pages_path
  end

  def getresources
    if verify_user
      if params[:disp] == "iphone" && params[:dec_id].present? && params[:sid].present?
        @lsd_check = LsdDecision.find(params[:dec_id], select: "lsd_checklist_id")
        @checklist_resources = LsdResource.find_all_by_lsd_checklists_id(@lsd_check.lsd_checklist_id)
        @checklist_commissions = LsdResource.list_allCommissionResources(@lsd_check.lsd_checklist_id)

        render layout: false
      end
    end
  end

  private

  # Helper method to format numbers with commas
  def format_number(number)
    number_size = number.size
    return number if number_size <= 3

    "#{number[0, number_size - 3]},#{number[number_size - 3, number_size]}"
  end

  def set_images_lang
    @images_lang = I18n.locale.to_s
  end

  def set_decision_stats(decisions)
    @totalbypublicdecisions = decisions.map { |dec| LsdDecision.countbydecision(dec.d_name) }
    @totallikesbypublicdecision = decisions.map { |dec| LsdDecisionlike.where(lsd_decisions_id: dec.id).count }
    @totalcommentsbypublicdecision = decisions.map { |dec| LsdDecisioncomment.where(lsd_decisions_id: dec.id, state: "active").count }
  end

  def set_random_public_decisions(public_decisions)
    @publicdecisions_random2 = Array.new(15, 0)
    @publicdecisions_random = []
    5.times do
      rand_val = rand(15)
      if @publicdecisions_random2[rand_val].zero?
        @publicdecisions_random2[rand_val] = 1
        @publicdecisions_random << public_decisions[rand_val]
      end
    end
  end

  def set_total_decisions
    @total_decisions = LsdDecision.total_decisions_homepage.total.to_s
    @total_decisions = format_number(@total_decisions)
  end

  def format_number(number)
    number.size > 3 ? "#{number[0..-4]},#{number[-3..]}" : number
  end

  def set_check_names
    LsdChecklist.list_all(I18n.locale).each_with_object({}) do |checklist, hash|
      hash[checklist.id] = checklist.locale.strip.parameterize
    end
  end

  def fetch_public_decisions_for_helpothers
    if @tmp_id_decision.present?
      tmp_name = LsdDecision.find(@tmp_id_decision).d_name
      LsdDecision.publicDecisions(I18n.locale, @decisiontypesearch, tmp_name)
    else
      LsdDecision.publicDecisions(I18n.locale, @decisiontypesearch, "")
    end
  end

  def count_decisions_for_checklist(checklist)
    LsdDecision.countbydecision_checklist(LsdDecision.get_checklisttranslation_by_id(checklist[:id])).sum(&:total).to_i
  end

  def set_checklist_meta
    @breadcrumb = "<a href=\"#\"> #{t 'Breadcrumbs.page_checklists'}</a>".html_safe
    @useremail = session[:user_login]
    @page_title = "Expert decision checklists and advice you should consider when trying to decide."
    @meta_description = "Get advice from lists of important factors and alternatives you should review in order to decide on your best option."
  end

  def set_resource_meta
    @breadcrumb = "<a href=\"#\"> #{t 'Breadcrumbs.page_resources'}</a>".html_safe
    @page_title = "College Career Money Decision Resources"
    @meta_description = "List of useful resources for advice and tips that will help you decide what you should do."
  end

  def set_poll_meta
    @breadcrumb = "<a href=\"#\"> #{t 'Breadcrumbs.page_polls'}</a>".html_safe
    @page_title = "Help Make Smart Community Decisions"
    @meta_description = "Decide to share your opinions, ask for help, and give Simon advice for how he should improve his decision tools."
  end
  # Set breadcrumb
  def set_breadcrumb(page_key, url = "#")
    @breadcrumb = "<a href=\"#\"> #{t("Breadcrumbs.page_#{page_key}")}</a>".html_safe
  end

  # Set page title
  def set_page_title(title)
    @page_title = title
  end

  # Set images language
  def set_images_lang
    @images_lang = I18n.locale
  end

  # Fetch decision categories
  def getdecisioncategories
    if valid_request?
      category_label = "FOO"
      json_categories = []

      @lsd_checklist.each do |checklist|
        if category_label != checklist.category_key
          json_categories << { id: checklist.category_key, name: t("pages.Checklists.txt_category_#{checklist.category_key}") }
        end
        category_label = checklist.category_key
      end

      render json: { result: json_categories, sid: "#{@cod_verify_iphone}-#{params[:sid]}", status: :ok }
    else
      render json: { result: [ { code: "2" } ], status: :internal_server_error }
    end
  end

  # Fetch decision types by category
  def getdecisiontypes
    if valid_request?
      json_categories = []

      @lsd_checklist.each do |checklist|
        if params[:catid] == checklist.category_key
          json_categories << { id: checklist.id, name: checklist.locale }
        end
      end

      if json_categories.any?
        render json: { result: json_categories, sid: "#{@cod_verify_iphone}-#{params[:sid]}", status: :ok }
      else
        render json: { result: [], sid: "#{@cod_verify_iphone}-#{params[:sid]}", status: :ok }
      end
    else
      render json: { result: [ { code: "2" } ], status: :internal_server_error }
    end
  end

  # Fetch alternatives for a decision type
  def getalternatives
    if valid_request?
      @json_result = { result: [], sid: "#{@cod_verify_iphone}-#{params[:sid]}", status: :ok }

      checklist = LsdChecklist.find_by(id: params[:check_id])
      if checklist&.has_alternative
        @alternatives = LsdAlternative.where(lsd_checklists_id: checklist.id, status: "1").order("#{params[:locale]} ASC")

        if @alternatives.any?
          json_alternatives = @alternatives.map { |alt| { id: alt.id, name: alt[params[:locale]] } }
          @json_result[:result] = json_alternatives
        end
      end

      render json: @json_result
    else
      render json: { result: [], sid: "#{@cod_verify_iphone}-#{params[:sid]}", status: :ok }
    end
  end

  # Fetch factor categories for a checklist
  def getfactorcategories
    if valid_request?
      checklist = LsdChecklist.find_by(id: params[:check_id])
      if checklist
        @locale = params[:locale]
        @factors = LsdFactorlist.returnFactorList(@locale, checklist)
        @checklistcategories = LsdChecklist.factorcategories(checklist).strip.split(",")
        @categorynamesHash = {}
        @factorsIdHash = {}
        @factorsNameHash = {}

        LsdFactorlist. factor_help_list(@categorynamesHash, @factorsIdHash, @factorsNameHash, @checklistcategories, @factors, @locale)

        json_factors = @checklistcategories.map do |category|
          { id: category, name: @categorynamesHash[category] }
        end

        render json: { result: json_factors, sid: "#{@cod_verify_iphone}-#{params[:sid]}", status: :ok }
      else
        render json: { result: [], sid: "#{@cod_verify_iphone}-#{params[:sid]}", status: :ok }
      end
    else
      render json: { result: [], sid: "#{@cod_verify_iphone}-#{params[:sid]}", status: :ok }
    end
  end

  # Fetch factors for a decision type and category
  def getfactors
    if valid_request?
      checklist = LsdChecklist.find_by(id: params[:check_id])
      if checklist
        @locale = params[:locale]
        @factors = LsdFactorlist.returnFactorList_ws(@locale, checklist)

        if @factors.any?
          json_factors = @factors.map { |factor| { id: factor.id, name: factor.name } }
          render json: { result: json_factors, sid: "#{@cod_verify_iphone}-#{params[:sid]}", status: :ok }
        else
          render json: { result: [], sid: "#{@cod_verify_iphone}-#{params[:sid]}", status: :ok }
        end
      else
        render json: { result: [], sid: "#{@cod_verify_iphone}-#{params[:sid]}", status: :ok }
      end
    else
      render json: { result: [], sid: "#{@cod_verify_iphone}-#{params[:sid]}", status: :ok }
    end
  end

  # Verify the user and handle validation
  def verify_user
    # Implement the verification logic here
  end

  # Sanitize parameters
  def sanitize_params
    params[:sid] = params[:sid].strip.presence
    params[:catid] = params[:catid].strip.presence if params[:catid].present?
    params[:check_id] = params[:check_id].strip.presence if params[:check_id].present?
  end

  # Validate the request parameters
  def valid_request?
    params[:locale].in?([ "en-US", "es-MX" ]) && params[:disp] == "iphone" && params[:sid].present?
  end

  def getfactorsimportance
    if verify_user
      @json_result = "{\"result\" : [{ \"code\" : \"2\" }], \"status\" : \"500\"}"

      if params[:disp] == "iphone" && params[:dec_id].present? && params[:sid].present?
        @decisionId = params[:dec_id]
        @lsd_decisionfactorData = LsdDecisionfactor.list_all(@decisionId) # list of factors ordered by df_importance.

        if @lsd_decisionfactorData.present?
          @total_factors = @lsd_decisionfactorData.size
          @ids_factoralternatives = ""

          @json_result = "{ \"id\" : \"#{@lsd_decisionfactorData[0][:id]}\", \"name\" : \"#{@lsd_decisionfactorData[0][:df_name]}\", \"importance\" : \"#{@lsd_decisionfactorData[0][:df_importance]}\" }, "
          @ids_factoralternatives += @lsd_decisionfactorData[0][:id].to_s
          count = 1
          @lsd_decisionfactorData[1..].each_with_index do |factor, i|
            count += 1
            @json_result += "{ \"id\" : \"#{factor[:id]}\", \"name\" : \"#{factor[:df_name]}\", \"importance\" : \"#{factor[:df_importance]}\" }, "
            @ids_factoralternatives += "|" + factor[:id].to_s
          end
          @json_result = "{\"result\" : [ " + @json_result[0, @json_result.length-2] + " ], \"edit\" : [ { \"actual_factors\" : \"|#{@ids_factoralternatives}\" } ], \"importance\" : [ { \"actualfactors\" : \"#{@ids_factoralternatives}\" } ], \"total_factors\" : \"#{count}\", \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\", \"status\" : \"200\" }"
        end
      end
      render json: @json_result
    end
  end

  def getmyalternatives
    if verify_user
      @json_result = "{\"result\" : [{ \"code\" : \"2\" }], \"status\" : \"500\"}"

      if params[:disp] == "iphone" && params[:dec_id].present? && params[:sid].present?
        @lsd_decisionalternative = LsdDecisionalternative.list_all(params[:dec_id])

        if @lsd_decisionalternative.present?
          @json_result = ""
          @ids_decisionsalternatives = ""
          count = 0
          @lsd_decisionalternative.each do |decisionalternative|
            count += 1
            @json_result += "{ \"id\" : \"#{decisionalternative[:id]}\", \"name\" : \"#{decisionalternative[:da_name]}\" }, "
            @ids_decisionsalternatives += "|" + decisionalternative[:id].to_s
          end
          @json_result = "{\"result\" : [ " + @json_result[0, @json_result.length-2] + " ], \"edit\" : [ { \"actual_alternatives\" : \"#{@ids_decisionsalternatives}\" } ], \"total_alternatives\" : \"#{count}\",  \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\", \"status\" : \"200\" }"
        end
      end
      render json: @json_result
    end
  end

  def getmydecisionscorefactors
    if verify_user
      @json_result = "{\"result\" : [{ \"code\" : \"2\" }], \"status\" : \"500\"}"

      if params[:disp] == "iphone" && params[:dec_id].present? && params[:sid].present?
        @decisionId = params[:dec_id]

        continue = true # verify if really exists the alt_id (id alternative)
        if LsdDecisionalternative.exists?(params[:alt_id])
          lsd_alternatives = LsdDecisionalternative.find(params[:alt_id])
        else
          continue = false
        end

        if continue && lsd_alternatives.lsd_decisions_id.to_s == params[:dec_id].to_s
          @lsd_decisionfactor = LsdDecisionfactor.list_all(@decisionId)
          @actualAlternative = params[:alt_id]
          @actualAlternative_name = LsdDecisionalternative.find(@actualAlternative).da_name

          # split factors scores
          @matchFactors_list = LsdDecisionscorefactor.getMatch(@actualAlternative, @decisionId)

          @matchFactors = @matchFactors_list.split(";") # factorid:score ; factorid:score ...
          @factorscores = Hash.new
          @matchFactors.each do |factor|
            temp = factor.split(":")  # factor_id : score
            @factorscores[temp[0]] = temp[1]
          end

          @fctrs = ""
          @fctrs_list = ""
          @lsd_decisionfactor.each do |val|
            @fctrs += "{ \"factor_id\" : \"#{val.id}\", \"factor_name\" : \"#{val.df_name}\", \"factor_score\" : \"#{@factorscores[val.id.to_s]}\" }, "
            @fctrs_list += "|#{val.id}"
          end

          @json_result = "{ \"result\" : [ { \"alternative_name\" : \"#{@actualAlternative_name}\", \"factors\" : [ #{@fctrs[0, @fctrs.length-2]} ] } ], \"factors\" : \"#{@fctrs_list}\", \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\", \"status\" : \"200\" }"
        end
      end
      render json: @json_result
    end
  end

  def gettoptenfactors
    if verify_user
      @json_result = "{\"result\" : [{ \"code\" : \"2\" }], \"status\" : \"500\"}"

      if params[:disp] == "iphone" && params[:sid].present?
        if params[:check_id].present?
          @toptenfactors = LsdFactorlist.get_top10factorsbydecision(params[:check_id], params[:locale])

          @json_result = ""
          @toptenfactors.each do |factor|
            @json_result += "{ \"factor_total\" : \"#{factor.total}\", \"factor_id\" : \"#{factor.id}\", \"factor_name\" : \"#{factor.df_name}\" }, "
          end
          @json_result = "{\"result\" : [ #{@json_result[0, @json_result.size-2]} ], \"status\" : \"200\"}"
        else
          @json_result = "{\"result\" : \"\", \"status\" : \"200\", \"code\" : \"9\" }"
        end
      end
      render json: @json_result
    end
  end
end # end class
