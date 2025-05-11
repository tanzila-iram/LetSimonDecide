class LsdEmailerController < ApplicationController
  before_action :verify_user, except: [ :sendgemail ]
  skip_before_action :verify_authenticity_token, only: [ :sendgemail ]
  def recommendsimon
    email_title = "#{t 'Emailer.recommendothers.txt_title'}"
    subject = "#{t 'Emailer.recommendothers.txt_subject'}"
    username = session[:user_publicname]

    recipient = params[:email][:to].split(",").map(&:to_s)
    message = params[:email][:fkmsg]

    LsdEmailer.deliver_recommendOthers(
      recipient,
      subject,
      message,
      email_title,
      session[:locale],
      username,
      "#{t 'Emailer.email_from_name'}"
    )

    flash[:emailok] = 1

    respond_to do |format|
      format.html { redirect_to lsd_decisions_path }
    end
  end

  def lifeprofile
    recipient = params[:email][:to].split(",").map(&:to_s)

    email_params = email_params_for_lifeprofile
    LsdEmailer.deliver_lifeprofile(
      recipient,
      email_params,
      session[:user_id],
      session[:locale],
      session[:user_publicname],
      LsdUser.find(session[:user_id], select: [ "login" ]).login
    )

    flash[:emailok] = 1
    redirect_to lsd_lifeprofiles_path("/show")
  end

  def decisionsummary
    recipient = params[:email][:to].split(",").map(&:to_s)

    email_params = email_params_for_decisionsummary
    tie_text = t("section.My_Decisions.txt_upps_tie")
    LsdEmailer.deliver_decisionsummary(
      recipient,
      email_params,
      session[:user_decision],
      session[:user_id],
      session[:user_publicname],
      session[:locale],
      tie_text,
      t("date.month_names"),
      t("Emailer.simonURL"),
      LsdUser.find(session[:user_id], select: [ "login" ]).login
    )

    flash[:emailok] = 1
    redirect_to lsd_decisions_path("/show/decisionsummary")
  end

  def decisionactionplan
    recipient = params[:email][:to].split(",").map(&:to_s)

    email_params = email_params_for_decisionactionplan
    LsdEmailer.deliver_decisionactionplan(
      recipient,
      email_params,
      session[:user_decision],
      session[:locale],
      t("date.month_names"),
      t("section.My_Decisions.txt_upps_tie"),
      LsdUser.find(session[:user_id], select: [ "login" ]).login
    )

    flash[:emailok] = 1
    redirect_to edit_lsd_decisionactionplan_path(session[:user_decision])
  end

  def sendquestionnaire
    LsdEmailer.deliver_sendquestionnaire(params, session[:user_publicname], session[:user_login])
    render plain: "1"
  end

  def sendgemail
    recipient = params[:emailto].split(",").map(&:to_s)
    if session[:user_id]
      verify_user
      # LsdEmailer.sendgemail(
      #   recipient,
      #   params[:message],
      #   session[:user_publicname],
      #   session[:user_login],
      #   t("bottombar.txt_generic_email_subject"),
      #   session[:locale]
      # ).deliver_now
    else
      # LsdEmailer.sendgemail(
      #   recipient,
      #   params[:message],
      #   params[:gemailname],
      #   params[:gemailfrom],
      #   t("bottombar.txt_generic_email_subject"),
      #   I18n.locale
      # ).deliver_now
    end

    render plain: "1"
  end

  private

  def email_params_for_lifeprofile
    params.require(:email).permit(:to, :subject, :from)
  end

  def email_params_for_decisionsummary
    params.require(:email).permit(:to, :subject, :from)
  end

  def email_params_for_decisionactionplan
    params.require(:email).permit(:to, :subject, :from)
  end

  def verify_user
    check = LsdUser.check_session(session[:user_id], t("Emailer.simonURL"))
    if check != 0
      flash[:check_session] = 1
      redirect_to check
    end
  end
end
