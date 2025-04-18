class LsdDecisionstylesController < ApplicationController
  before_action :verify_user, only: [ :new, :create ]

  # GET /lsd_decisionstyles
  def index
    redirect_to "/"
  end

  # GET /lsd_decisionstyles/1
  def show
    @lsd_decisionstyle = LsdDecisionstyle.find_by_lsd_users_id(session[:user_id])
    @user_login = session[:user_login]
          
    # urls for back and next navegation
    @next_url = lsd_lifeprofiles_path + "/show"
    @back_url = lsd_decisionstyles_path + "/#{session[:user_id]}/edit"
  
    @hide_sidebar_right = 1
    @show = 1
    
    # Set Simon Bubble message based on decision style
    if @lsd_decisionstyle
      case @lsd_decisionstyle.ds_style
      when "opt_decisionstyle_intuitive"
        @simonBubbleSays = I18n.t('section.SimonBubble.decisionstyle_result_opt_decisionstyle_intuitive')
      when "opt_decisionstyle_balanced"
        @simonBubbleSays = I18n.t('section.SimonBubble.decisionstyle_result_opt_decisionstyle_balanced')
      when "opt_decisionstyle_analytical"
        @simonBubbleSays = I18n.t('section.SimonBubble.decisionstyle_result_opt_decisionstyle_analytical')
      else
        @simonBubbleSays = "Do you step on the gas or the brakes when it comes to researching cars?"
      end
    else
      @simonBubbleSays = "Do you step on the gas or the brakes when it comes to researching cars?"
    end
  
    respond_to do |format|
      format.html # show.html.erb
    end
  end

  # GET /lsd_decisionstyles/new
  def new
    @simonBubbleSays = "Do you step on the gas or the brakes when it comes to researching cars?."

    if LsdDecisionstyle.count_records(session[:user_id]) >0
      redirect_to edit_lsd_decisionstyle_path(session[:user_id])
    else
      @lsd_decisionstyle = LsdDecisionstyle.new
      @user_login = session[:user_login]
      @locale = session[:locale]

      @jQuery = "new_lsd_decisionstyle"
      @show=0 # for simmon bubble text

      respond_to do |format|
        format.html # new.html.erb
      end
    end # end if
  end

  # GET /lsd_decisionstyles/1/edit
  def edit
    @simonBubbleSays = "Do you step on the gas or the brakes when it comes to researching cars?."
    @lsd_decisionstyle = LsdDecisionstyle.find_by_lsd_users_id(session[:user_id])
    @user_login = session[:user_login]
    @locale = session[:locale]
    @values = @lsd_decisionstyle.ds_answers.split ":"

    @jQuery = "edit_lsd_decisionstyle_#{@lsd_decisionstyle.id}"
    @show=0 # for simmon bubble text
  end

  # POST /lsd_decisionstyles
  def create
    params[:lsd_decisionstyle][:lsd_users_id] = session[:user_id]

    # Ensure ds_questions is set
    params[:lsd_decisionstyle][:ds_questions] ||= "default_question_value"

    # Initialize hash with default value 0
    hash = Hash.new(0)
    hash["A"] = 0
    hash["B"] = 0
    hash["I"] = 0

    # Increment counts safely
    [ params[:lsd_decisionstyle][:ds_answers], params[:ds_answers2], params[:ds_answers3],
     params[:ds_answers4], params[:ds_answers5] ].each do |answer|
      hash[answer.to_s] += 1
    end

    # Construct ds_answers string
    params[:lsd_decisionstyle][:ds_answers] = [
      params[:lsd_decisionstyle][:ds_answers], params[:ds_answers2],
      params[:ds_answers3], params[:ds_answers4], params[:ds_answers5]
    ].compact.join(":")

    # Calculate style score
    @style = hash["A"] + (hash["B"] * 3) + (hash["I"] * 5)

    # Determine ds_style
    params[:lsd_decisionstyle][:ds_style] = if @style <= 11
      "opt_decisionstyle_analytical"
    elsif @style <= 18
      "opt_decisionstyle_balanced"
    else
      "opt_decisionstyle_intuitive"
    end

    # Create new record using strong parameters
    @lsd_decisionstyle = LsdDecisionstyle.new(lsd_decisionstyle_params)

    respond_to do |format|
      if @lsd_decisionstyle.save
        if params[:comeback].to_s == "1"
          LsdUser.update_comeback("'lsd_decisionstyles'", session[:user_id])
          format.html { redirect_to lsd_decisions_path }
        else
          flash[:from_edit] = "yeap" # Show animation
          format.html { redirect_to lsd_decisionstyles_path + "/show" }
        end
      else
        format.html { render action: "new" }
      end
    end
  end


  # PUT /lsd_decisionstyles/1
  def update
    # Convert 'comeback' to an integer if needed
    comeback_value = params[:comeback].to_i

    # Initialize the hash for ds_answers calculation
    hash = Hash.new(0)
    hash["A"] = 0
    hash["B"] = 0
    hash["I"] = 0
    hash[params[:lsd_decisionstyle][:ds_answers].to_s] += 1
    hash[params[:ds_answers2].to_s] += 1
    hash[params[:ds_answers3].to_s] += 1
    hash[params[:ds_answers4].to_s] += 1
    hash[params[:ds_answers5].to_s] += 1

    params[:lsd_decisionstyle][:ds_answers] = [
      params[:lsd_decisionstyle][:ds_answers],
      params[:ds_answers2],
      params[:ds_answers3],
      params[:ds_answers4],
      params[:ds_answers5]
    ].compact.join(":")

    @style = hash["A"] + (hash["B"] * 3) + (hash["I"] * 5)

    if @style <= 11
      params[:lsd_decisionstyle][:ds_style] = "opt_decisionstyle_analytical"
    elsif @style <= 18
      params[:lsd_decisionstyle][:ds_style] = "opt_decisionstyle_balanced"
    else
      params[:lsd_decisionstyle][:ds_style] = "opt_decisionstyle_intuitive"
    end

    @lsd_decisionstyle = LsdDecisionstyle.find(params[:id])

    respond_to do |format|
      # Use `permit` to filter the parameters for security
      puts "Received Parameters: #{params.inspect}"

      if @lsd_decisionstyle.update(params.require(:lsd_decisionstyle).permit(:ds_answers, :ds_style, :ds_questions, :lsd_users_id))
        LsdDecision.closeDecision(session[:user_id])
        if comeback_value == 1
          LsdUser.update_comeback("'lsd_decisionstyles'", session[:user_id])
          format.html { redirect_to lsd_decisions_path }
        else
          LsdUser.update_comeback("lsd_lifeprofiles", session[:user_id])
          flash[:from_edit] = "yeap" # to show animation
          format.html { redirect_to lsd_decisionstyles_path + "/show" }
        end
      else
        format.html { render action: "edit" }
      end
    end
  end

  # DELETE /lsd_decisionstyles/1
  def destroy
    @lsd_decisionstyle = LsdDecisionstyle.find(params[:id])
    @lsd_decisionstyle.destroy

    respond_to do |format|
      format.html { redirect_to(lsd_decisionstyles_url) }
    end
  end

  private

  def lsd_decisionstyle_params
    params.require(:lsd_decisionstyle).permit(:lsd_users_id, :ds_questions, :ds_answers, :ds_style)
  end
end
