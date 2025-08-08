class ApplicationController < ActionController::Base
  include AuthenticatedSystem
  rescue_from ActiveRecord::RecordNotFound, with: :error_404

  helper :all # Include all helpers globally

  # Protect from forgery with the Rails default
  protect_from_forgery with: :exception

  # Applications configuration
  before_action :force_session_locale
  before_action :login_from_cookie
  before_action :require_payment!

  # Force I18n.locale to always match session locale - highest priority
  def force_session_locale
   
    # If we have a session locale, it overrides everything
    if session[:locale].present? && I18n.available_locales.map(&:to_s).include?(session[:locale].to_s)
      I18n.locale = session[:locale].to_sym

      # Ensure cookie is consistent with session
      if cookies[:lang_token] != session[:locale]
        cookies.permanent[:lang_token] = {
          value: session[:locale],
          expires: 1.year.from_now,
          secure: Rails.env.production?,
          httponly: true
        }
        Rails.logger.info "UPDATED COOKIE TO MATCH SESSION: #{session[:locale]}"
      end
    elsif cookies[:lang_token].present? && I18n.available_locales.map(&:to_s).include?(cookies[:lang_token].to_s)
      # No session but valid cookie
      session[:locale] = cookies[:lang_token]
      I18n.locale = cookies[:lang_token].to_sym
      Rails.logger.info "SETTING SESSION AND LOCALE FROM COOKIE: #{cookies[:lang_token]}"
    end

  end

  def default_url_options
    # Don't add locale parameter to URLs
    # This ensures clean URLs without the locale parameter
    {}
  end

  def change_locale
    locale = params[:locale].to_s
    if I18n.available_locales.map(&:to_s).include?(locale)
      # Hard-set all persistence layers (session first)
      session[:locale] = locale
      cookies.permanent[:lang_token] = {
        value: locale,
        expires: 1.year.from_now,
        secure: Rails.env.production?,
        httponly: true
      }
      I18n.locale = locale.to_sym

      Rails.logger.info "LANGUAGE CHANGED TO: #{locale}"
    end

    # Redirect back but remove locale parameter from the URL
    redirect_back_without_locale
  end

  def redirect_back_without_locale
    # Get the referrer URL
    referer = request.referer

    if referer.present?
      # Remove any locale parameter from the URL
      clean_url = referer.gsub(/[?&]locale=[^&]+(&|$)/, '\1')
      # Fix any trailing '&' or '?' characters
      clean_url = clean_url.chomp('?').chomp('&')
      redirect_to clean_url
    else
      redirect_to root_path
    end
  end

  def error_404
    render file: Rails.root.join("public", "404.html"), layout: false, status: :not_found
  end

  private



  def locale_valid?(locale)
    locale.present? && I18n.available_locales.map(&:to_s).include?(locale.to_s)
  end

  def locale_already_persisted?(locale)
    session[:locale].to_s == locale.to_s &&
    cookies[:lang_token].to_s == locale.to_s
  end

  def log_locale_state(prefix)
    Rails.logger.info "#{prefix}:"
    Rails.logger.info "  I18n.locale: #{I18n.locale}"
    Rails.logger.info "  Session: #{session[:locale].inspect}"
    Rails.logger.info "  Cookie: #{cookies[:lang_token].inspect}"
    Rails.logger.info "  Params: #{params[:locale].inspect}"
  end

  def persist_locale(locale)
    return unless locale_valid?(locale)

    locale = locale.to_s
    session[:locale] = locale
    cookies.permanent[:lang_token] = {
      value: locale,
      expires: 1.year.from_now,
      secure: Rails.env.production?,
      httponly: true
    }

    # Make sure I18n.locale is also set
    I18n.locale = locale.to_sym

    Rails.logger.info "PERSISTED LOCALE: #{locale}"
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
    # Only set from profile if no locale preference exists
    unless session[:locale].present? || cookies[:lang_token].present?
      if @profile.up_language.present? && locale_valid?(@profile.up_language)
        persist_locale(@profile.up_language)
      end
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
    # Only set default locale if no preference exists
    unless session[:locale].present? || cookies[:lang_token].present?
      persist_locale(I18n.default_locale)
    end

    session[:user_publicname] = ""
    redirect_to new_lsd_userprofile_path
  end

  def require_payment!
    # Always skip if not logged in
    return unless session[:user_id].present? || logged_in?

    user = current_lsd_user.presence || LsdUser.find_by(id: session[:user_id])
    return unless user

    if controller_name == 'lsd_decisions' && action_name.in?(%w[new create edit update destroy])
      unless user.payments.succeeded.exists?
        redirect_to payment_plans_path,
          alert: "Please choose a plan and complete payment to continue."
      end
    end
  end

end
