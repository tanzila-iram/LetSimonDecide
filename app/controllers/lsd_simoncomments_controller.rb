class LsdSimoncommentsController < ApplicationController
  before_action :verify_user, only: [ :create, :destroy ] # Updated to use before_action
  before_action :set_lsd_simoncomment, only: [ :destroy ] # DRY up the destroy action

  # GET /lsd_simoncomments
  def index
    respond_to do |format|
      format.html { render plain: "Controlador de Simon Comments (Foro)" }
    end
  end

  # GET /lsd_simoncomments/1
  def show
    redirect_to root_path
  end

  # GET /lsd_simoncomments/new
  def new
    redirect_to root_path
  end

  # GET /lsd_simoncomments/1/edit
  def edit
    redirect_to root_path
  end

  # POST /lsd_simoncomments
  def create
    # Adjust owner value if user_id is 10 (moved to separate method for clarity)
    if session[:user_id].blank?
      # Allow anonymous comments
      params[:lsd_simoncomments][:lsd_users_id] = 0
    else
      # Do something for logged-in users
      verify_user
    end

    set_owner_value_if_needed
  
    # Convert special characters to HTML entities
    sanitize_input
  
    @lsd_simoncomment = LsdSimoncomment.new(simoncomment_params)
    
    # Set the locale explicitly (either from params or I18n.locale)
    @lsd_simoncomment.locale = params[:lang] || I18n.locale.to_s

    if session[:user_id].present?
      params[:lsd_simoncomments][:lsd_users_id] = session[:user_id]
    else
      params[:lsd_simoncomments][:lsd_users_id] = nil
    end
      
    if @lsd_simoncomment.save
      render_response_success
    else
      render_response_error
    end
  end

  # PUT /lsd_simoncomments/1
  def update
    # Not implemented in the original code, can be added later if needed
  end

  # DELETE /lsd_simoncomments/1
  def destroy
    @lsd_simoncomment.destroy

    respond_to do |format|
      format.html { redirect_to community_decisions_simonites_say_path(anchor: "content_foro") }
    end
  end

  private

  # Verifies if the user session exists. If not, redirect to home
  def verify_user
    return if session[:user_id].blank? # ⬅️ Skip verification if no session user
  
    check = LsdUser.check_session(session[:user_id], I18n.t("Emailer.simonURL"))
  
    if check != 0
      flash[:check_session] = 1
  
      if check =~ /\Ahttp(s)?:\/\//
        redirect_to check, allow_other_host: true
      else
        redirect_to check
      end
    end
  end
  

  # Finds the Simon comment by ID for the destroy action
  def set_lsd_simoncomment
    @lsd_simoncomment = LsdSimoncomment.find(params[:id])
  end

  # Sanitizes the input fields before saving
  def sanitize_input
    params[:lsd_simoncomments][:sc_publicname] = ERB::Util.h(params[:lsd_simoncomments][:sc_publicname])
    params[:lsd_simoncomments][:sc_message] = CGI.escapeHTML(params[:lsd_simoncomments][:sc_message])
    params[:lsd_simoncomments][:locale] = I18n.locale
  end

  # Sets the owner value if user ID is 10
  def set_owner_value_if_needed
    if session[:user_id].to_i == 10
      params[:lsd_simoncomments][:sc_ownersimon] = 1
    end
  end

  # Returns success HTML response after saving the comment
  def render_response_success
    resp = "<table width=\"690\">
              <tr>
                <td>#{"<img src=\"/images/simon1.gif\">" if @lsd_simoncomment.sc_ownersimon.to_i == 1}
                    <strong>#{@lsd_simoncomment.sc_publicname}</strong><br />
                    <small>one second ago</small>
                </td>
              </tr>
              <tr>
                <td class=\"table_comments\">#{@lsd_simoncomment.sc_message}</td>
              </tr>
            </table>"
    render plain: resp
  end

  # Returns error HTML response if saving the comment fails
  def render_response_error
    render plain: "error"
  end

  # Permits the allowed parameters for Simon comment
  def simoncomment_params
    params.require(:lsd_simoncomments).permit(:lsd_users_id, :sc_publicname, :sc_message, :sc_ownersimon, :locale)
  end
end
