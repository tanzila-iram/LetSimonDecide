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
      @crumb = helpers.safe_join([
      view_context.link_to(t("Breadcrumbs.user_registration"))
    ], " ")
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
    #----new jucachap [parametros GET enviados desde conexion movil]
    if params[:disp].nil? #&& params[:key].nil?
      verify_authenticity_token
    end
    #----end jucachap

    cookies.delete :auth_token
    #forget password option
    if(!params[:emailpassword].nil? && params[:emailpassword]=="1")
      @lsd_user = LsdUser.find_by_login(params[:login])
      if(!@lsd_user.nil?)
            @user_hash = Hash.new
            @user_hash["pswd"] = LsdUser.rand_password
            @user_hash["login"] = @lsd_user.login
            @user_hash["salt"] = ""
            session[:locale] = session[:locale] || I18n.default_locale
            # LsdEmailer.deliver_forgotpassword(@lsd_user.login, @user_hash["login"], @user_hash["pswd"], "#{t 'Emailer.forgotpassword.txt_subject'}", session[:locale], "#{t 'section.app_name'}")
            I18n.locale = session[:locale] || I18n.default_locale
            LsdEmailer.forgotpassword(
              recipient: @lsd_user.login,
              recipient_login: @user_hash["login"],
              recipient_pswd: @user_hash["pswd"],
              subject_txt: I18n.t("Emailer.forgotpassword.txt_subject"),
              locale: session[:locale],
              from: I18n.t("section.app_name")
            ).deliver_later

            @lsd_user.user_password = LsdUser.encrypt_updatepswd(@user_hash)
            @lsd_user.salt = @user_hash["salt"]
            @lsd_user.save(validate: false) #does not do validations
            flash[:forgotPswdEmail] = (t 'Emailer.forgotpassword.txt_notitication')
            redirect_to new_lsd_session_path
      else #life profile does not exist
        flash[:notice] = (@lsd_user.nil?) ? (t 'Emailer.forgotpassword.txt_information_not_found') : "username does not have account profile"
        @crumb = (t 'Breadcrumbs.forgot_password')
        respond_to do |format|
          format.html { render :action => "forgotpassword" }
        end
      end
    else
      #create new
      # protects against session fixation attacks, wreaks havoc with request forgery protection.
      params[:lsd_user][:activationcode] = LsdUser.make_activation_code
      @lsd_user = LsdUser.new(lsd_user_params)
      @lsd_user.user_email = lsd_user_params[:login]
      @lsd_user.login = lsd_user_params[:login]
      @lsd_user.activationcode = LsdUser.make_activation_code
      respond_to do |format|
        if @lsd_user.save
          self.current_lsd_user = @lsd_user
          # Always find the profile (created by callback) and update with user input, if any
          if @lsd_user.lsd_userprofile && params[:lsd_userprofile]
            @lsd_user.lsd_userprofile.update(lsd_user_profile_params)
          end
        
          send_welcome_email
          set_session_and_cookies
        
          @ch = ""
          if !cookies[:ch_selected].nil?
            @ch = cookies[:ch_selected].to_s
            cookies.delete :ch_selected
          end
        
          format.html do
            # If they haven’t paid yet, send them to the plans page
            if @lsd_user.payments.succeeded.none?
              redirect_to payment_plans_path,
                          alert: "Please choose a plan and complete payment to continue."
            else
              # Otherwise continue into the app
              redirect_to lsd_decisions_path(ch: @ch)
            end
          end
        else
          #new IPHONE(jucachap)
          if params[:disp] == "iphone" #&& !params[:key].nil? #El key pasado por GET podria ser el User Agent de Iphone
            result_code = LsdUser.find_by_login(params[:lsd_user][:login]).nil? ? "" : ", \"code\" : \"1\""
            format.json { render :text => "{ \"result\" : [ { \"status\" :  \"500\" #{result_code} } ] }", :status => "500" }
          else# end IPHONE(jucachap)
            @yearArray = Array.new
            LsdUserprofile.birthday_year(@yearArray)

            @crumb = (t 'Breadcrumbs.user_registration')
            format.html { render :action => "new" }
          end

        end #end if
      end #end respond_to
   end #end else if :emailpassword
  end #end def create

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
    session[:user_publicname] = current_lsd_user.lsd_userprofile.up_publicname.presence || ""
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
    profile = @lsd_user.lsd_userprofile
    session[:user_publicname] = profile&.up_publicname || ""    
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
