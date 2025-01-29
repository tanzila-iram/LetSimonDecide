class LsdDecisionstylesController < ApplicationController
  before_action :verify_user
  before_action :set_lsd_decisionstyle, only: [ :show, :edit, :update, :destroy ]

  # GET /lsd_decisionstyles
  def index
    redirect_to root_path
  end

  # GET /lsd_decisionstyles/1
  def show
    @user_login = session[:user_login]
    @next_url = lsd_lifeprofiles_path + "/show"
    @back_url = edit_lsd_decisionstyle_path(session[:user_id])
    @hide_sidebar_right = 1
    @show = 1
  end

  # GET /lsd_decisionstyles/new
  def new
    if LsdDecisionstyle.exists?(lsd_users_id: session[:user_id])
      redirect_to edit_lsd_decisionstyle_path(session[:user_id])
    else
      @lsd_decisionstyle = LsdDecisionstyle.new
      @user_login = session[:user_login]
      @locale = session[:locale]
      @jQuery = "new_lsd_decisionstyle"
      @show = 0
    end
  end

  # GET /lsd_decisionstyles/1/edit
  def edit
    @user_login = session[:user_login]
    @locale = session[:locale]
    @values = @lsd_decisionstyle.ds_answers.split(":")
    @jQuery = "edit_lsd_decisionstyle_#{@lsd_decisionstyle.id}"
    @show = 0
  end

  # POST /lsd_decisionstyles
  def create
    style = calculate_style(params[:ds_answers], params[:ds_answers2], params[:ds_answers3], params[:ds_answers4], params[:ds_answers5])

    @lsd_decisionstyle = LsdDecisionstyle.new(lsd_decisionstyle_params.merge(
      lsd_users_id: session[:user_id],
      ds_answers: [ params[:ds_answers], params[:ds_answers2], params[:ds_answers3], params[:ds_answers4], params[:ds_answers5] ].join(":"),
      ds_style: style
    ))

    respond_to do |format|
      if @lsd_decisionstyle.save
        handle_post_save(format)
      else
        format.html { render :new }
      end
    end
  end

  # PUT /lsd_decisionstyles/1
  def update
    style = calculate_style(params[:ds_answers], params[:ds_answers2], params[:ds_answers3], params[:ds_answers4], params[:ds_answers5])

    if @lsd_decisionstyle.update(lsd_decisionstyle_params.merge(
      ds_answers: [ params[:ds_answers], params[:ds_answers2], params[:ds_answers3], params[:ds_answers4], params[:ds_answers5] ].join(":"),
      ds_style: style
    ))
      handle_post_update
    else
      render :edit
    end
  end

  # DELETE /lsd_decisionstyles/1
  def destroy
    @lsd_decisionstyle.destroy
    redirect_to lsd_decisionstyles_url
  end

  private

  def lsd_decisionstyle_params
    params.require(:lsd_decisionstyle).permit(:ds_answers, :ds_style)
  end

  def set_lsd_decisionstyle
    @lsd_decisionstyle = LsdDecisionstyle.find_by_lsd_users_id(session[:user_id]) || LsdDecisionstyle.find(params[:id])
  end


  def calculate_style(*answers)
    hash = Hash.new(0)
    answers.each { |answer| hash[answer.to_s] += 1 }

    style_value = hash["A"] + (hash["B"] * 3) + (hash["I"] * 5)

    if style_value <= 11
      "opt_decisionstyle_analytical"
    elsif style_value <= 18
      "opt_decisionstyle_balanced"
    else
      "opt_decisionstyle_intuitive"
    end
  end

  def handle_post_save(format)
    if params[:comeback].to_s == "1"
      LsdUser.update_comeback("'lsd_decisionstyles'", session[:user_id])
      format.html { redirect_to lsd_decisions_path }
    else
      flash[:from_edit] = "yeap"
      format.html { redirect_to lsd_decisionstyle_path(@lsd_decisionstyle) }
    end
  end

  def handle_post_update
    LsdDecision.closeDecision(session[:user_id])

    if params[:comeback].to_s == "1"
      LsdUser.update_comeback("'lsd_decisionstyles'", session[:user_id])
      redirect_to lsd_decisions_path
    else
      LsdUser.update_comeback("'lsd_lifeprofiles'", session[:user_id])
      flash[:from_edit] = "yeap"
      redirect_to lsd_decisionstyle_path(@lsd_decisionstyle)
    end
  end
end
