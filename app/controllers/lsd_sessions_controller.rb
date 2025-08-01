class LsdSessionsController < ApplicationController
  # Include the authentication system
  include AuthenticatedSystem

  protect_from_forgery except: [ :create, :xd_receiver ]

  # GET /lsd_sessions/new
  def new
    @simonbubble = if flash[:loginunsucess].present? && flash[:loginunsucess] == 1
                     t("section.SimonBubble.login_wrongpassword")
    elsif flash[:check_session].present?
                     t("section.SimonBubble.login_check_session")
    else
                     ""
    end

    @pagetitle = if flash[:loginunsucess].present? && flash[:loginunsucess] == 1
                   t("section.Login.msg_logged_unsuccessfully")
    else
                   t("topbar.sign_in")
    end

    @text = if flash[:loginunsucess].present? && flash[:loginunsucess] == 1
              t("section.Login.txt_msg_check_capslock_key")
    elsif flash[:check_session].present?
              t("section.Login.txt_msg_check_session")
    else
              t("section.Login.txt_msg_login")
    end

    @Breadcrumbs = if flash[:loginunsucess].present? && flash[:loginunsucess] == 1
                    t("Breadcrumbs.session_verify_user")
    else
                    t("topbar.sign_in")
    end

    cookies[:tocommentsback] = lsd_decisions_path + "/new?ch=#{params[:ch]}" if params[:ch].present?

    if params[:from].to_s == "viewcomments"
      @lsd_decision = LsdDecision.find(params[:de])
      cookies[:tocommentsback] = "/decision-making/#{@lsd_decision.lsd_checklist_id.to_i == 0 ? (@lsd_decision.d_language == 'en-US' ? 'help-me-decide' : 'ayudame-a-decidir') : @lsd_decision.d_name.strip.gsub(/COPY-/, '').gsub(/\s/, '-').gsub(/[^\w-]/, '').downcase}/#{params[:de]}"
    end

    respond_to do |format|
      format.html
      format.json { render json: { result: [ { email: { type: "string", length: 100 }, password: { type: "string", length: 15 } } ], status: "200" } }
    end
  end

  # POST /lsd_sessions
  def create
    
    if params[:login].blank? || params[:password].blank?
      errors = []
      errors << "The e-mail address is required" if params[:login].blank?
      errors << "The password is required" if params[:password].blank?
      flash[:alert] = errors.join('<br>').html_safe
      flash[:loginunsucess] = 1
      flash[:actuallogin] = params[:login]
      redirect_to new_lsd_session_path
      return
    end
  
    # Check if the request is coming from Facebook
    conex_faceb = request.env["HTTP_REFERER"].to_s
    params[:disp] = "facebook" if conex_faceb.include?("http://apps.facebook.com/letsimondecide/") && params[:disp].nil?
  
    verify_authenticity_token unless params[:disp] == "facebook"
  
    self.current_lsd_user = LsdUser.authenticate(params[:login], params[:password])
    if current_lsd_user.present? && current_lsd_user.blocked?
      redirect_to lsd_users_show_blocked_message_path
      return
    end
  
    if logged_in?
      if self.current_lsd_user.state == "active"
        # Remember me option
        if params[:rememberme] == "1"
          self.current_lsd_user.remember_me
          cookies[:auth_token] = { value: self.current_lsd_user.remember_token, expires: self.current_lsd_user.remember_token_expires_at }
        end
  
        # Store session information
        session[:user_login] = params[:login]
        @lsd_user_id = LsdUser.find_by_login(params[:login])
        session[:user_id] = @lsd_user_id.id

        if current_lsd_user.payments.succeeded.none?
          redirect_to payment_plans_path,
            alert: "Please choose a plan and complete payment to continue."
          return
        end
  
        @profile = LsdUserprofile.getresume_record(session[:user_id])
        if @profile.present?
          session[:locale] = params[:locale] || @profile.up_language
          session[:user_publicname] = @profile.up_publicname
          session[:user_codepromo] = @profile.up_promo_code
  
          cookies[:lang_token] = { value: session[:locale], expires: self.current_lsd_user.remember_token_expires_at }
          cookies[:blog_token] = { value: "#{session[:user_publicname]}&&#{session[:user_id]}", expires: 1.week.from_now.utc }
          cookies[:user_token] = { value: params[:login], expires: 3.week.from_now.utc }
  
          if params[:disp] == "iphone"
            if @lsd_user_id.state == "active"
              i_code = "i" + LsdUser.make_code_iphone[0, 18] + "-#{session[:user_id]}"
              LsdUser.update_all("activationcode = '#{i_code}'", id: session[:user_id])
              render json: { result: [ { sid: i_code } ], status: "200" }, status: "200"
              reset_session
            else
              render json: { result: [ { status: "500", code: "5" } ] }, status: "500"
            end
          else
            redirect_to @lsd_user_id.user_sectioncomeback != "lsd_lifeprofiles" ? "/#{@lsd_user_id.user_sectioncomeback}/#{session[:user_id]}/edit" : cookies[:tocommentsback].presence || lsd_decisions_path
          end
        else
          session[:locale] = params[:locale] || "en-US"
          session[:user_publicname] = ""
          redirect_to new_lsd_userprofile_path
        end
      else
        flash[:notice] = "1"
        redirect_to lsd_users_path + "/show/activatemessage"
      end
    else
      flash[:alert] = "User does not exist. Please check your login credentials or Register."
      flash[:loginunsucess] = 1
     
      redirect_to new_lsd_session_path
    end
  end

  # DELETE /lsd_session/1
  def destroy
    self.current_lsd_user.forget_me if logged_in?
    cookies.delete :auth_token
    cookies.delete :blog_token
    cookies.delete :ch_selected
    reset_session
    redirect_to root_path
  end

  def xd_receiver
    render html: <<~HTML
      <!DOCTYPE html>
      <html xmlns="http://www.w3.org/1999/xhtml">
        <head><title>xd</title></head>
        <body><script src="http://static.ak.facebook.com/js/api_lib/v0.4/XdCommReceiver.js" type="text/javascript"></script></body>
      </html>
    HTML
  end

  def fb_session
    uid_user_fb = params[:fb_uid]
    response = "0"

    @user_fb = LsdUser.find_by(facebook_user_id: uid_user_fb)

    if @user_fb.present?
      if @user_fb.login == "#{@user_fb.facebook_user_id}@fbconnect.com"
        response = "#{@user_fb.id}"
      elsif cookies[:ch_selected].present?
        response = cookies[:ch_selected]
        cookies.delete :ch_selected
      else
        response = "-1"
      end

      @user_fb_public_name = LsdUserprofile.find(@user_fb.id)
      session[:user_login] = @user_fb.login
      session[:user_id] = @user_fb.id
      session[:locale] = @user_fb.user_lang
      session[:user_publicname] = @user_fb_public_name.up_publicname
      session[:user_fb_uid] = params[:fb_uid]
    else
      @lsd_user = LsdUser.create!(
        login: "#{uid_user_fb}@fbconnect.com",
        password: "sol123",
        salt: "2044404add338d10e1a602fe92aabe75733e7111",
        user_lang: params[:fb_locale],
        user_hearaboutus: "opt_hear_about_facebook",
        state: "active",
        facebook_user_id: uid_user_fb
      )

      @lsd_userprofile = LsdUserprofile.create!(
        id: @lsd_user.id,
        up_publicname: params[:fb_name],
        up_firstname: params[:fb_fn],
        up_lastname: params[:fb_ln],
        up_countrycode: "opt_country_united_states",
        up_gender: params[:fb_sex] == "female" ? "opt_gender_female" : "opt_gender_male",
        up_birthday: params[:fb_birthday],
        up_language: @lsd_user.user_lang
      )

      session[:user_login] = @lsd_user.login
      session[:user_id] = @lsd_user.id
      session[:locale] = @lsd_user.user_lang
      session[:user_publicname] = @lsd_userprofile.up_publicname
      session[:user_fb_uid] = params[:fb_uid]

      cookies[:lang_token] = { value: session[:locale], expires: @lsd_user.remember_token_expires_at }
      cookies[:blog_token] = { value: "#{session[:user_publicname]}&&#{session[:user_id]}", expires: 1.week.from_now.utc }
      cookies[:user_token] = { value: params[:user_login], expires: 3.week.from_now.utc }
    end

    render html: response
  end

  def fb_linkaccounts
    uid_user_fb = params[:fb_uid]
    response = "0"

    if session[:user_id].present?
      @fb_user = LsdUser.find(session[:user_id])
      if @fb_user.facebook_user_id.blank?
        @fb_user.update(facebook_user_id: uid_user_fb)
        response = "#{session[:user_id]}"
      end
    end

    render html: response
  end

  private

  # Strong parameters for the LsdUser attributes
  def lsd_user_params
    params.require(:lsd_user).permit(
      :login, :user_password, :salt, :user_email, :user_picture, :user_lang,
      :user_role, :user_hearaboutus, :user_creationdate, :user_activationdate,
      :user_updatedate, :user_sectioncomeback, :activationcode, :state,
      :remember_token, :remember_token_expires_at, :user_activation_notification_count,
      :facebook_user_id
    )
  end
end
