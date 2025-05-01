class ApplicationController < ActionController::Base
  include AuthenticatedSystem

  helper :all # Include all helpers globally

  # Protect from forgery with the Rails default
  protect_from_forgery with: :exception

  # Set up callbacks
  before_action :set_locale
  before_action :login_from_cookie

  private

  # Set the locale for the application
  def set_locale
    # Update session locale if passed in params and it's valid
    session[:locale] = params[:locale] if params[:locale].present? && LOCALES_AVAILABLE.include?(params[:locale])

    # Determine locale based on browser settings
    http_accepted_language = I18n.default_locale
    if (http_language_header = request.env["HTTP_ACCEPT_LANGUAGE"]).present?
      http_accepted_language = parse_http_language(http_language_header)
    end

    # Set locale from session, cookies, or default
    I18n.locale = session[:locale] || cookies[:lang_token] || http_accepted_language

    # Ensure locales are loaded
    I18n.load_path += Dir[Rails.root.join("config", "locales", "*.{rb,yml}")]

    # Redirect to user profile setup if necessary
    if params[:userprofile] == "1"
      redirect_to new_lsd_userprofile_path
    end
  end

  # Parse the HTTP_ACCEPT_LANGUAGE header to determine the user's preferred language
  def parse_http_language(header)
    header.split(",").each do |lang|
      case lang.split("-")[0]
      when "en"
        return "en-US"
      when "es"
        return "es-MX"
      end
    end
    I18n.default_locale
  end

  # Verify user session or redirect to the home page
  def verify_user
    if params[:sid].blank?
      handle_user_session
    else
      handle_user_authentication
    end
  end

  def handle_user_session
    if session[:user_id].blank?
      redirect_to new_lsd_user_path  # Redirect to the new decision path
    else
      check_session
    end
  end

  def check_session
    check = LsdUser.check_session(session[:user_id], t("Emailer.simonURL"))
    if check.zero?
      nil
    else
      flash[:check_session] = 1
      redirect_to check
    end
  end

  def handle_user_authentication
    values_login = params[:sid].to_s.split("-")
    @cod_verify_iphone = values_login[0]
    params[:sid] = values_login[1]

    @lsd_user = LsdUser.find_by(id: params[:sid])
    lsddecision = params[:dec_id] ? LsdDecision.find_by(id: params[:dec_id]) : nil

    validate_user_and_decision(lsddecision)
  end

  def validate_user_and_decision(lsddecision)
    assoc_decisionanduser = params[:dec_id] ? LsdDecision.exists?(id: params[:dec_id], lsd_users_id: params[:sid]) : true

    if params[:disp] == "iphone" && valid_iphone_user?
      validate_decision(lsddecision, assoc_decisionanduser)
    else
      render json: { result: [ { status: "500", code: "4" } ] }
    end
  end

  def valid_iphone_user?
    params[:sid].present? && @lsd_user&.activationcode == "#{@cod_verify_iphone}-#{params[:sid]}"
  end

  def validate_decision(lsddecision, assoc_decisionanduser)
    if lsddecision.nil?
      render json: { result: [ { status: "500", code: "7" } ] }
    elsif !assoc_decisionanduser
      render json: { result: [ { status: "500", code: "8" } ] }
    else
      true
    end
  end

  # Attempt to log in via an expiring token in the cookie
  def login_from_cookie
    return if session[:user_id].present?

    user = cookies[:auth_token] && LsdUser.find_by(remember_token: cookies[:auth_token])
    return unless user&.remember_token?

    user.remember_me
    cookies[:auth_token] = { value: user.remember_token, expires: user.remember_token_expires_at }
    set_user_session(user)
  end

  def set_user_session(user)
    self.current_lsd_user = user
    session[:user_login] = user.login
    session[:user_id] = user.id

    @profile = LsdUserprofile.getresume_record(user.id)
    if @profile
      configure_user_session_with_profile(user)
    else
      configure_default_session
    end
  end

  def configure_user_session_with_profile(user)
    session[:locale] = params[:locale].presence || @profile.up_language
    session[:user_publicname] = @profile.up_publicname
    cookies[:lang_token] = { value: session[:locale], expires: 2.weeks.from_now.utc }
    cookies[:blog_token] = { value: "#{session[:user_publicname]}&&#{session[:user_id]}", expires: 1.week.from_now.utc }
    redirect_to lsd_decisions_path
  end

  def configure_default_session
    session[:locale] = params[:locale].presence || "en-US"
    session[:user_publicname] = ""
    redirect_to new_lsd_userprofile_path
  end
end
