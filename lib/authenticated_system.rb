module AuthenticatedSystem
  extend ActiveSupport::Concern

  included do
    helper_method :current_lsd_user, :logged_in?
  end

  protected

  # Returns true if the user is logged in.
  # Preloads @current_lsd_user if the user is logged in.
  def logged_in?
    !!current_lsd_user
  end

  # Accesses the current user from the session or other sources.
  def current_lsd_user
    @current_lsd_user ||= (login_from_session || login_from_basic_auth || login_from_cookie) unless @current_lsd_user == false
  end

  # Store the given user in the session.
  def current_lsd_user=(new_lsd_user)
    session[:lsd_user_id] = new_lsd_user ? new_lsd_user.id : nil
    @current_lsd_user = new_lsd_user || false
  end

  # Check if the user is authorized.
  # Override in controllers to implement custom authorization logic.
  def authorized?
    logged_in?
  end

  # Filter method to enforce login.
  # Use `before_action :login_required` in controllers.
  def login_required
    authorized? || access_denied
  end

  # Redirect when access is denied.
  def access_denied
    respond_to do |format|
      format.html do
        store_location
        redirect_to new_lsd_session_path, alert: "Please log in to access this page."
      end
      format.json { render json: { error: "Access denied" }, status: :unauthorized }
      format.any do
        request_http_basic_authentication "Web Password"
      end
    end
  end

  # Store the current request URI in the session.
  def store_location
    session[:return_to] = request.fullpath
  end

  # Redirect to the stored URI or a default path.
  def redirect_back_or_default(default)
    redirect_to(session.delete(:return_to) || default)
  end

  # Attempt to log in from the session.
  def login_from_session
    self.current_lsd_user = LsdUser.find_by(id: session[:lsd_users_id]) if session[:lsd_users_id]
  end

  # Attempt to log in via HTTP Basic Authentication.
  def login_from_basic_auth
    authenticate_with_http_basic do |username, password|
      self.current_lsd_user = LsdUser.authenticate(username, password)
    end
  end

  # Attempt to log in using a cookie token.
  def login_from_cookie
    token = cookies.encrypted[:auth_token]
    return unless token

    lsd_user = LsdUser.find_by(remember_token: token)
    if lsd_user&.remember_token?
      cookies.encrypted[:auth_token] = { value: lsd_user.remember_token, expires: lsd_user.remember_token_expires_at }
      self.current_lsd_user = lsd_user
    end
  end
end
