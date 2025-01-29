class LsdUsersController < ApplicationController
  # AuthenticationSystem is included in ApplicationController instead
  include AuthenticatedSystem

  protect_from_forgery except: :create

  # GET /lsd_users/new
  def new
    if session[:user_id].present?
      redirect_to lsd_decisions_path
    else
      @lsd_user = LsdUser.new
      @yearArray = []
      LsdUserprofile.birthday_year(@yearArray)
      @crumb = t("Breadcrumbs.user_registration")
      cookies[:ch_selected] = params[:ch].presence || ""

      render :new
    end
  end

  # GET /lsd_users/edit/#
  def edit
    if session[:user_id].nil?
      redirect_to root_path
    else
      @crumb = t("Breadcrumbs.user_edit")
      @dont_show_form = params[:id].to_s != session[:user_id].to_s

      @lsd_user = LsdUser.find(params[:id])
      @lsd_user_profile = LsdUserprofile.find(params[:id])

      if params[:result].present?
        bad_pass = params[:pass].present? ? "Your Password Is Incorrect" : "Your Login Already Exists or is Incorrect."
        @_error = "Your data cannot be saved! Please fill the form again. #{bad_pass}"
      end

      @yearArray = []
      LsdUserprofile.birthday_year(@yearArray)

      render :edit
    end
  end

  # GET /lsd_users/show/forgotpassword
  def forgotpassword
    @yearArray = []
    LsdUserprofile.birthday_year(@yearArray)
    flash[:notice] = ""
    @crumb = t("Breadcrumbs.forgot_password")
  end

  # POST /lsd_users
  def create
    # Handle token verification if `params[:disp]` is nil
    verify_authenticity_token if params[:disp].nil?

    # Clear authentication cookies
    cookies.delete :auth_token

    # Handle "forgot password" flow
    if params[:emailpassword] == "1"
      if params[:lsd_user].present? && params[:lsd_user][:login].present?
        @lsd_user = LsdUser.find_by_login(params[:lsd_user][:login])

        if @lsd_user.present?
          # Generate a random password and update user information
          user_hash = { "pswd" => LsdUser.rand_password, "login" => @lsd_user.login, "salt" => "" }
          session[:locale] ||= I18n.default_locale

          # Send the forgot password email
          LsdEmailer.deliver_forgotpassword(
            @lsd_user.login,
            user_hash["login"],
            user_hash["pswd"],
            t("Emailer.forgotpassword.txt_subject"),
            session[:locale],
            t("section.app_name")
          )

          # Update user password
          @lsd_user.update(user_password: LsdUser.encrypt_updatepswd(user_hash), salt: user_hash["salt"])

          flash[:forgotPswdEmail] = t("Emailer.forgotpassword.txt_notitication")
          redirect_to new_lsd_session_path
        else
          # User not found
          flash[:notice] = t("Emailer.forgotpassword.txt_information_not_found")
          @crumb = t("Breadcrumbs.forgot_password")
          render :forgotpassword
        end
      else
        flash[:notice] = t("Emailer.forgotpassword.txt_information_not_found")
        render :forgotpassword
      end
    else
      @lsd_user = LsdUser.new(lsd_user_params)
      @lsd_user.user_email = lsd_user_params[:login]
      @lsd_user.login = lsd_user_params[:login]
      @lsd_user.activationcode = LsdUser.make_activation_code
      if @lsd_user.save
        create_user_profile
        send_welcome_email
        set_session_and_cookies

        redirect_to lsd_decisions_path(ch: cookies[:ch_selected].presence)
      else
        handle_create_error
      end
    end
  end


  # PUT /lsd_users/update
  def update
    @lsd_user = LsdUser.find(params[:id])

    if valid_password? && valid_login?
      if @lsd_user.update(lsd_user_params)
        session[:user_login] = @lsd_user.login
        @lsd_user_profile = @lsd_user.build_profile(lsd_user_profile_params)

        if @lsd_user_profile.save
          session[:user_publicname] = @lsd_user_profile.up_publicname
          redirect_to lsd_decisions_new_path(ch: cookies[:ch_selected].presence)
        else
          flash[:notice_user] = t("Alerts.txt_save_userprofile_error")
          redirect_to edit_lsd_user_path(@lsd_user)
        end
      else
        flash[:notice_user] = t("Alerts.txt_save_user_error")
        redirect_to edit_lsd_user_path(@lsd_user)
      end
    else
      flash[:notice_user] = t("Alerts.txt_valid_email")
      redirect_to edit_lsd_user_path(@lsd_user)
    end
  end

  # GET /activate/activationcode
  def activate
    self.current_lsd_user = LsdUser.find_and_activate(params[:activation_code])
    session[:user_login] = current_lsd_user.login
    session[:user_id] = current_lsd_user.id
    session[:locale] = current_lsd_user.user_lang
    redirect_to new_lsd_userprofile_path
  rescue LsdUser::ActivationCodeNotFound
    flash[:notice] = "Activation code does not found"
    redirect_to lsd_users_show_activatemessage_path
  rescue LsdUser::AlreadyActivated
    flash[:notice] = t("section.Register.txt_msg_account_already_activated")
    redirect_to new_lsd_session_path
  end

  private

  def lsd_user_params
    params.require(:lsd_user).permit(
      :login, :login_confirm, :user_password, :salt, :user_email, :user_picture,
      :user_lang, :user_role, :user_hearaboutus, :activationcode, :state,
      :remember_token, :remember_token_expires_at,
      :user_activation_notification_count, :facebook_user_id,
      :password, :password_confirmation, :accept_terms
    )
  end

  def lsd_user_profile_params
    params.require(:lsd_userprofile).permit(:up_publicname, :up_birthday)
  end

  def valid_password?
    params[:lsd_user][:password].strip.present? && params[:lsd_user][:password_confirmation].strip.present? && params[:lsd_user][:password] == params[:lsd_user][:password_confirmation]
  end

  def valid_login?
    params[:lsd_user][:login].strip.present? && params[:lsd_user][:login] =~ /^([^@\s]+)@((?:[-a-z0-9]+\.)+[a-z]{2,})$/i && !LsdUser.exists?(login: params[:lsd_user][:login])
  end

  def create_user_profile
    @lsd_user_profile = LsdUserprofile.new(lsd_user_profile_params)
    @lsd_user_profile.id = @lsd_user.id
    @lsd_user_profile.save
  end

  def send_welcome_email
    LsdMailer.welcome_email(@lsd_user).deliver_later
    # LsdEmailer.deliver_welcome(@lsd_user.login, @lsd_user.login, @lsd_user.password, @lsd_user.activationcode, t("Emailer.welcome.subject"), @lsd_user.user_lang, t("section.app_name"))
  end

  def set_session_and_cookies
    session[:user_login] = @lsd_user.login
    session[:user_id] = @lsd_user.id
    session[:locale] = params[:locale].presence || I18n.locale
    session[:user_publicname] = @lsd_user_profile.up_publicname

    cookies[:lang_token] = { value: session[:locale], expires: @lsd_user.remember_token_expires_at }
    cookies[:blog_token] = { value: "#{session[:user_publicname]}&&#{session[:user_id]}", expires: 1.week.from_now.utc }
    cookies[:user_token] = { value: @lsd_user.login, expires: 3.week.from_now.utc }
  end

  def handle_create_error
    @yearArray = []
    LsdUserprofile.birthday_year(@yearArray)
    @crumb = t("Breadcrumbs.user_registration")
    render :new
  end
end
