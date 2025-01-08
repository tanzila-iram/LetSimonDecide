class LsdDecisionalternativesController < ApplicationController
  before_action :verify_user
  protect_from_forgery except: [ :create, :update, :destroy ]

  # GET /lsd_decisionalternatives
  def index
    redirect_to root_path
  end

  # GET /lsd_decisionalternatives/1
  def show
    redirect_to root_path
  end

  # GET /lsd_decisionalternatives/new
  def new
    if LsdDecisionalternative.count_records(session[:user_decision]) > 0
      redirect_to edit_lsd_decisionalternative_path(session[:user_decision])
    else
      setup_new_alternative
    end
  end

  # GET /lsd_decisionalternatives/1/edit
  def edit
    setup_edit_alternative
  end

  # POST /lsd_decisionalternatives
  def create
    @lsd_decisionalternative = LsdDecisionalternative.new(lsd_decisionalternative_params)

    if @lsd_decisionalternative.save
      redirect_to edit_lsd_decisionalternative_path(@lsd_decisionalternative)
    else
      render :new
    end
  end

  # PATCH/PUT /lsd_decisionalternatives/1
  def update
    @lsd_decisionalternative = LsdDecisionalternative.find(params[:id])

    if @lsd_decisionalternative.update(lsd_decisionalternative_params)
      redirect_to edit_lsd_decisionalternative_path(@lsd_decisionalternative)
    else
      render :edit
    end
  end

  # DELETE /lsd_decisionalternatives/1
  def destroy
    @lsd_decisionalternative = LsdDecisionalternative.find(params[:id])
    @lsd_decisionalternative.destroy
    redirect_to lsd_decisionalternatives_path
  end

  private

  def lsd_decisionalternative_params
    params.require(:lsd_decisionalternative).permit(:lsd_decisions_id, :da_name, :lsd_alternatives_id)
  end

  def verify_user
    # Assuming this method checks user session and redirects accordingly
  end

  def setup_new_alternative
    @user_login = session[:user_login]
    @decision_name = session[:user_decisionName]
    @decision_id = session[:user_decision]
    checklist = LsdDecision.decision_checklist_id(@decision_id)

    @help_alternatives = if checklist > 0 && LsdChecklist.has_alternative(checklist)
                           LsdAlternative.where(lsd_checklists_id: checklist, status: "1").order(session[:locale])
    end

    @lsd_decisionalternative = LsdDecisionalternative.new
    @simon_bubble_says = "alternatives_new"
    @jQuery = "new_lsd_decisionalternative"
    @hidden_tools = LsdDecision.hidden_tools(@decision_id)

    setup_search_results(checklist)

    respond_to do |format|
      format.html
    end
  end

  def setup_edit_alternative
    @lsd_decisionalternative = LsdDecisionalternative.list_all(session[:user_decision])
    @user_login = session[:user_login]
    @decision_name = session[:user_decisionName]
    @decision_id = session[:user_decision]
    @simon_bubble_says = "alternatives_edit"
    @jQuery = "edit_lsd_decisionalternative_#{@decision_id}"
    @hidden_tools = LsdDecision.hidden_tools(@decision_id)
    @back_url = new_lsd_decision_tools_path

    checklist = LsdDecision.decision_checklist_id(@decision_id)
    @help_alternatives = if checklist > 0 && LsdChecklist.has_alternative(checklist)
                           LsdAlternative.where(lsd_checklists_id: checklist, status: "1").order(session[:locale])
    end

    setup_search_results(checklist)
  end

  def setup_search_results(checklist)
    @result_set = if checklist.to_i == 0
                    perform_google_search(session[:user_decisionName])
    else
                    perform_wiki_search(checklist)
    end
  end

  def perform_google_search(query)
    response = Faraday.get("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{URI.encode(query)}")
    JSON.parse(response.body)
  end

  def perform_wiki_search(checklist)
    pattern = LsdChecklist.wiki(checklist, session[:locale])
    return unless pattern.present? && pattern != "foo"

    locale = session[:locale].split("-").first
    response = Faraday.get("http://#{locale}.wikipedia.org/w/api.php", {
      action: "opensearch",
      search: pattern,
      format: "json"
    })

    JSON.parse(response.body)
  end
end
