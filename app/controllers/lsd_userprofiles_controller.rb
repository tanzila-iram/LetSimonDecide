class LsdUserprofilesController < ApplicationController
  before_action :verify_user, only: [ :edit, :update, :destroy ]

  # GET /lsd_userprofiles
  def index
    redirect_to root_path
  end

  # GET /lsd_userprofiles/1
  def show
    redirect_to root_path
  end

  def client_promocode
    @lsd_promocode = LsdUserprofile.find_promocode(params[:promocode])
    render plain: @lsd_promocode
  end

  # GET /lsd_userprofiles/new
  def new
    if LsdUserprofile.existrecord(session[:user_id])
      redirect_to lsd_userprofile_path
    else
      @lsd_userprofile = LsdUserprofile.new
      @user_login = session[:user_login]
      @jQuery = "new_lsd_userprofile"

      @countries = LsdCountry.all

      @disable_navegation = true

      @yearArray = []
      LsdUserprofile.birthday_year(@yearArray)

      # @occupation = LsdUserprofile::OCCUPATIONS # Assuming you define this constant in your model

      respond_to do |format|
        format.html
      end
    end
  end

  # GET /lsd_userprofiles/1/edit
  def edit
    @lsd_userprofile = LsdUserprofile.find(session[:user_id])
    @countries = LsdCountry.all
    @date_array = @lsd_userprofile.up_birthday.to_s(:db).split("-")
    @user_login = session[:user_login]
    @jQuery = "edit_lsd_userprofile_#{session[:user_id]}"
    @disable_navegation = false
    @yearArray = []
    LsdUserprofile.birthday_year(@yearArray)

    @occupation = LsdUserprofile::OCCUPATIONS

    # Identifier if Facebook connect exists
    @lsd_user = LsdUser.find(session[:user_id])
    @put_button_link_accounts = @lsd_user.facebook_user_id.blank?
  end

  # POST /lsd_userprofiles
  def create
    if params[:lsd_userprofile][:up_education] != "opt_education_college"
      params[:lsd_userprofile][:up_collegeyear] = ""
    end
    @lsd_userprofile = LsdUserprofile.new(userprofile_params)
    @lsd_userprofile.id = session[:user_id]

    if params[:change_password].present? && params[:password_confirmation].present?
      @lsd_user = LsdUser.find(session[:user_id])
      user_hash = { "pswd" => params[:change_password], "login" => @lsd_user.login, "salt" => "" }
      @lsd_user.user_password = LsdUser.encrypt_updatepswd(user_hash)
      @lsd_user.salt = user_hash["salt"]
      @lsd_user.save(validate: false)
    end

    respond_to do |format|
      if @lsd_userprofile.save
        session[:locale] = params[:lsd_userprofile][:up_language]
        session[:user_publicname] = params[:lsd_userprofile][:up_publicname]
        session[:user_codepromo] = params[:lsd_userprofile][:up_promo_code]

        cookies[:lang_token] = { value: session[:locale], expires: 2.weeks.from_now.utc }
        cookies[:blog_token] = { value: "#{session[:user_publicname]}&&#{session[:user_id]}", expires: 1.week.from_now.utc }

        if params[:fillprofile] == "1"
          format.html { redirect_to lsd_lifeprofiles_path }
        else
          format.html { redirect_to lsd_decisions_path }
        end
      else
        format.html { render :new }
      end
    end
  end

  # PUT /lsd_userprofiles/1
  def update
    @lsd_userprofile = LsdUserprofile.find(session[:user_id])
    if params[:lsd_userprofile][:up_education] != "opt_education_college"
      params[:lsd_userprofile][:up_collegeyear] = ""
    end

    respond_to do |format|
      if @lsd_userprofile.update(userprofile_params)
        session[:user_publicname] = params[:lsd_userprofile][:up_publicname]
        session[:locale] = params[:lsd_userprofile][:up_language]

        cookies[:lang_token] = { value: session[:locale], expires: 2.weeks.from_now.utc }
        cookies[:blog_token] = { value: "#{session[:user_publicname]}&&#{session[:user_id]}", expires: 1.week.from_now.utc }

        if params[:change_password].present? && params[:password_confirmation].present?
          @lsd_user = LsdUser.find(session[:user_id])
          user_hash = { "pswd" => params[:change_password], "login" => @lsd_user.login, "salt" => "" }
          @lsd_user.user_password = LsdUser.encrypt_updatepswd(user_hash)
          @lsd_user.salt = user_hash["salt"]
          @lsd_user.save(validate: false)
          LsdEmailer.deliver_sendchangepassword(@lsd_user.login, @lsd_user.login, params[:change_password], t("Emailer.changepassword.txt_changenote"), session[:locale])
        end
        format.html { redirect_to lsd_decisions_path }
      else
        format.html { render :edit }
      end
    end
  end

  # DELETE /lsd_userprofiles/1
  def destroy
    @lsd_userprofile = LsdUserprofile.find(session[:user_id])
    @lsd_userprofile.destroy

    respond_to do |format|
      format.html { redirect_to lsd_userprofiles_url }
      format.xml { head :ok }
    end
  end

  private

  def userprofile_params
    params.require(:lsd_userprofile).permit(
      :up_publicname, :up_firstname, :up_lastname, :up_language, :up_countrycode,
      :up_postalcode, :up_city, :up_gender, :up_birthday, :up_maritalstatus, :up_income,
      :up_education, :up_collegeyear, :up_occupation, :up_question, :up_answers, :up_panelparticipate,
      :up_promo_code
    )
  end
end
