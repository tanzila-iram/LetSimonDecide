class ApplicationController < ActionController::Base
  include AuthenticatedSystem

  helper :all # Include all helpers globally

  # Protect from forgery with the Rails default
  protect_from_forgery with: :exception

  # Set up callbacks
  before_action :set_locale
  before_action :login_from_cookie

  def default_url_options
    # Don't add locale parameter to URLs
    # This ensures clean URLs without the locale parameter
    {}
  end

  def change_locale
    locale = params[:locale].to_sym
    if I18n.available_locales.include?(locale)
      set_locale_persistence(locale)
      
      # Get the referer without any locale parameter
      referer_uri = URI(request.referer || root_path)
      base_path = referer_uri.path
      
      # Keep all query parameters except locale
      query_params = Rack::Utils.parse_query(referer_uri.query || "")
      query_params.delete("locale")
      
      # Construct the redirect URL without locale parameter
      redirect_url = base_path
      redirect_url += "?#{query_params.to_query}" if query_params.present?
      
      redirect_to redirect_url
    else
      redirect_back(fallback_location: root_path, alert: "Locale not available")
    end
  end


  private

  # Set the locale for the application
  def set_locale  
    # ----- OVERRIDE FOR TESTING -----
    # Force the locale from session/cookie if present, bypassing all other logic
    if session[:locale].present?
      locale_str = session[:locale].to_s
      if I18n.available_locales.map(&:to_s).include?(locale_str)
        Rails.logger.info "LOCALE DEBUG - FORCE OVERRIDE using session locale: #{locale_str}"
        I18n.locale = locale_str.to_sym
        return
      end
    end
    
    if cookies[:lang_token].present?
      locale_str = cookies[:lang_token].to_s
      if I18n.available_locales.map(&:to_s).include?(locale_str)
        Rails.logger.info "LOCALE DEBUG - FORCE OVERRIDE using cookie locale: #{locale_str}"
        session[:locale] = locale_str # Make sure session is in sync
        I18n.locale = locale_str.to_sym
        return
      end
    end
    # ----- END OVERRIDE -----
    
    # Normal flow below - if we reach here, the overrides didn't work
    Rails.logger.info "LOCALE DEBUG - Session locale: #{session[:locale].inspect}"
    Rails.logger.info "LOCALE DEBUG - Cookie locale: #{cookies[:lang_token].inspect}"
    
    locale_to_set = nil
    
    # 1. Explicit param (highest priority - from URL or change_locale action)
    if params[:locale].present?
      locale_str = params[:locale].to_s
      Rails.logger.info "LOCALE DEBUG - Checking param locale: #{locale_str}"
      if I18n.available_locales.map(&:to_s).include?(locale_str)
        locale_to_set = locale_str
        Rails.logger.info "LOCALE DEBUG - Using param locale: #{locale_to_set}"
      end
    
    # 2. User's explicit choice from session/cookie
    elsif session[:locale].present?
      locale_str = session[:locale].to_s
      Rails.logger.info "LOCALE DEBUG - Checking session locale: #{locale_str}"
      if I18n.available_locales.map(&:to_s).include?(locale_str)
        locale_to_set = locale_str
        Rails.logger.info "LOCALE DEBUG - Using session locale: #{locale_to_set}"
      end
    
    elsif cookies[:lang_token].present?
      locale_str = cookies[:lang_token].to_s
      Rails.logger.info "LOCALE DEBUG - Checking cookie locale: #{locale_str}"
      if I18n.available_locales.map(&:to_s).include?(locale_str)
        locale_to_set = locale_str
        # Ensure session is in sync with cookie
        session[:locale] = locale_str
        Rails.logger.info "LOCALE DEBUG - Using cookie locale: #{locale_to_set}"
      end
    
    # 3. Browser preference (only if no explicit choice exists)
    elsif (browser_locale = extract_browser_locale)
      locale_str = browser_locale.to_s
      Rails.logger.info "LOCALE DEBUG - Checking browser locale: #{locale_str}"
      if I18n.available_locales.map(&:to_s).include?(locale_str)
        locale_to_set = locale_str
        Rails.logger.info "LOCALE DEBUG - Using browser locale: #{locale_to_set}"
      end
    end
    
    # 4. Fallback to default
    if locale_to_set.nil?
      locale_to_set = I18n.default_locale.to_s
      Rails.logger.info "LOCALE DEBUG - Using default locale: #{locale_to_set}"
    end
    
    # Apply the locale - convert to symbol as that's what I18n expects
    Rails.logger.info "LOCALE DEBUG - Setting locale to: #{locale_to_set} (as symbol: #{locale_to_set.to_sym})"
    I18n.locale = locale_to_set.to_sym
    
    # Log what we ended up with
    Rails.logger.info "LOCALE DEBUG - Final locale set to: #{I18n.locale}"
  end
  
  def set_locale_persistence(locale)
    locale = locale.to_s
    Rails.logger.debug "LOCALE PERSISTENCE - Setting locale to: #{locale}"
    
    # Make sure the locale is valid
    if I18n.available_locales.map(&:to_s).include?(locale)
      I18n.locale = locale
      session[:locale] = locale
      
      # Ensure cookie is properly set
      cookies.permanent[:lang_token] = { 
        value: locale, 
        expires: 1.year.from_now,
        secure: Rails.env.production?,
        httponly: true
      }
      
      Rails.logger.debug "LOCALE PERSISTENCE - Locale set to: #{locale}, session: #{session[:locale]}, cookie: #{cookies[:lang_token]}"
    else
      Rails.logger.warn "LOCALE PERSISTENCE - Invalid locale: #{locale}, available: #{I18n.available_locales.map(&:to_s)}"
    end
  end
  
  def extract_browser_locale
    return nil unless request.env['HTTP_ACCEPT_LANGUAGE']
    locale = request.env['HTTP_ACCEPT_LANGUAGE'].to_s.scan(/^[a-z]{2}/).first
    locale.present? ? locale : nil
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
      configure_user_session_with_profile
    else
      configure_default_session
    end
  end

  def configure_user_session_with_profile
    # Don't override existing locale preference if already set in URL
    unless params[:locale].present?
      locale = @profile.up_language.presence || I18n.default_locale.to_s
      Rails.logger.debug "USER SESSION - Setting locale from profile: #{locale}"
      set_locale_persistence(locale)
    end
    
    session[:user_publicname] = @profile.up_publicname
    cookies[:blog_token] = { 
      value: "#{session[:user_publicname]}&&#{session[:user_id]}", 
      expires: 1.week.from_now.utc,
      secure: Rails.env.production?,
      httponly: true
    }
    redirect_to lsd_decisions_path
  end

  def configure_default_session
    # Don't override existing locale preference if already set in URL
    unless params[:locale].present?
      set_locale_persistence(I18n.default_locale)
    end
    
    session[:user_publicname] = ""
    redirect_to new_lsd_userprofile_path
  end
end