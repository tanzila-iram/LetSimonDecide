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
      redirect_to lsd_userprofile_path(id: session[:user_id])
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
    @breadcrumb = "Account Profile"
    @countries = LsdCountry.all
    @user_login = session[:user_login]

    @jQuery = "edit_lsd_userprofile_#{session[:user_id]}"

    # Allows the user to navigate the application
    @disable_navegation = 0

    @yearArray = []
    LsdUserprofile.birthday_year(@yearArray)

    occupation_temp = {
      "opt_occupation_accounting_finance" => t("section.Additional_Information.opt_occupation_accounting_finance"),
      "opt_occupation_advertising_public_relations" => t("section.Additional_Information.opt_occupation_advertising_public_relations"),
      "opt_occupation_arts_entertainment_publishing" => t("section.Additional_Information.opt_occupation_arts_entertainment_publishing"),
      "opt_occupation_banking_mortgage" => t("section.Additional_Information.opt_occupation_banking_mortgage"),
      "opt_occupation_clerical_administrative" => t("section.Additional_Information.opt_occupation_clerical_administrative"),
      "opt_occupation_construction_facilities" => t("section.Additional_Information.opt_occupation_construction_facilities"),
      "opt_occupation_customer_service" => t("section.Additional_Information.opt_occupation_customer_service"),
      "opt_occupation_education_training" => t("section.Additional_Information.opt_occupation_education_training"),
      "opt_occupation_engineering_architecture" => t("section.Additional_Information.opt_occupation_engineering_architecture"),
      "opt_occupation_government_military" => t("section.Additional_Information.opt_occupation_government_military"),
      "opt_occupation_healthcare" => t("section.Additional_Information.opt_occupation_healthcare"),
      "opt_occupation_hospitality_travel" => t("section.Additional_Information.opt_occupation_hospitality_travel"),
      "opt_occupation_human_resources" => t("section.Additional_Information.opt_occupation_human_resources"),
      "opt_occupation_insurance" => t("section.Additional_Information.opt_occupation_insurance"),
      "opt_occupation_internet_new_media" => t("section.Additional_Information.opt_occupation_internet_new_media"),
      "opt_occupation_law_enforcement_security" => t("section.Additional_Information.opt_occupation_law_enforcement_security"),
      "opt_occupation_legal" => t("section.Additional_Information.opt_occupation_legal"),
      "opt_occupation_management_consulting" => t("section.Additional_Information.opt_occupation_management_consulting"),
      "opt_occupation_manufacturing_operations" => t("section.Additional_Information.opt_occupation_manufacturing_operations"),
      "opt_occupation_marketing" => t("section.Additional_Information.opt_occupation_marketing"),
      "opt_occupation_non_profit_volunteer" => t("section.Additional_Information.opt_occupation_non_profit_volunteer"),
      "opt_occupation_pharmaceutical_biotech" => t("section.Additional_Information.opt_occupation_pharmaceutical_biotech"),
      "opt_occupation_real_estate" => t("section.Additional_Information.opt_occupation_real_estate"),
      "opt_occupation_restaurant_food_service" => t("section.Additional_Information.opt_occupation_restaurant_food_service"),
      "opt_occupation_retail" => t("section.Additional_Information.opt_occupation_retail"),
      "opt_occupation_sales" => t("section.Additional_Information.opt_occupation_sales"),
      "opt_occupation_technology" => t("section.Additional_Information.opt_occupation_technology"),
      "opt_occupation_telecommunications" => t("section.Additional_Information.opt_occupation_telecommunications"),
      "opt_occupation_transportation_logistics" => t("section.Additional_Information.opt_occupation_transportation_logistics"),
      "opt_occupation_student" => t("section.Additional_Information.opt_occupation_student"),
      "opt_occupation_executive" => t("section.Additional_Information.opt_occupation_executive"),
      "opt_occupation_manager" => t("section.Additional_Information.opt_occupation_manager"),
      "opt_occupation_fullmother" => t("section.Additional_Information.opt_occupation_fullmother"),
      "opt_occupation_other" => t("section.Additional_Information.opt_occupation_other")
    }

    @occupation = occupation_temp.sort_by { |k, v| v }

    # Check if Facebook connect exists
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
  
    if params[:lsd_userprofile][:change_password].present? && params[:lsd_userprofile][:password_confirmation].present?
      @lsd_user = LsdUser.find(session[:user_id])
      user_hash = { "pswd" => params[:lsd_userprofile][:change_password], "login" => @lsd_user.login, "salt" => "" }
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

    # Truncate gender to 17 chars if needed
    if params[:lsd_userprofile][:up_gender].present?
      params[:lsd_userprofile][:up_gender] = params[:lsd_userprofile][:up_gender][0...17]
    end
    
    # Handle college year logic
    if params[:lsd_userprofile][:up_education] != "opt_education_college"
      params[:lsd_userprofile][:up_collegeyear] = ""
    end
  
    respond_to do |format|
      # Update profile attributes
      if @lsd_userprofile.update(userprofile_params.except(:change_password, :password_confirmation))
        session[:user_publicname] = params[:lsd_userprofile][:up_publicname]
        session[:locale] = params[:lsd_userprofile][:up_language]
  
        cookies[:lang_token] = { value: session[:locale], expires: 2.weeks.from_now.utc }
        cookies[:blog_token] = { value: "#{session[:user_publicname]}&&#{session[:user_id]}", expires: 1.week.from_now.utc }
  
        # Handle password change separately
        if params[:lsd_userprofile][:change_password].present? && 
           params[:lsd_userprofile][:password_confirmation].present?
          
          @lsd_user = LsdUser.find(session[:user_id])
          user_hash = { 
            "pswd" => params[:lsd_userprofile][:change_password],
            "login" => @lsd_user.login,
            "salt" => "" 
          }
          @lsd_user.user_password = LsdUser.encrypt_updatepswd(user_hash)
          @lsd_user.salt = user_hash["salt"]
          @lsd_user.save(validate: false)
          
          LsdEmailer.sendchangepassword(
            @lsd_user.login, 
            @lsd_user.login, 
            params[:lsd_userprofile][:change_password], 
            t("Emailer.changepassword.txt_changenote"), 
            session[:locale]
          )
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
