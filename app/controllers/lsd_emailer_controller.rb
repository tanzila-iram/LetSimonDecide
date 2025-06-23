class LsdEmailerController < ApplicationController
  before_action :verify_user, except: [ :sendgemail ]
  skip_before_action :verify_authenticity_token, only: [ :sendgemail, :sendquestionnaire ]
  def recommendsimon
    email_title = "#{t 'Emailer.recommendothers.txt_title'}"
    subject = "#{t 'Emailer.recommendothers.txt_subject'}"
    username = session[:user_publicname]

    recipient = params[:email][:to].split(",").map(&:to_s)
    message = params[:email][:fkmsg]

    LsdEmailer.recommendOthers(
      recipient,
      subject,
      message,
      email_title,
      session[:locale],
      username,
      "#{t 'Emailer.email_from_name'}"
    ).deliver_later

    flash[:emailok] = "Email sent successfully"
    redirect_to lsd_decisions_path
  end

  def lifeprofile
    recipient = Array.new
    emails_temp = params[:email][:to].split(",")
    for i in 0 .. emails_temp.size-1 do
        recipient.push(emails_temp[i].to_s)  # ["bill@microsoft.com", "steve@apple.com"]
    end
    message_params = email_params_for_decisionsummary
    message_params[:subject] = session[:user_publicname] +" #{t 'section.Life_Profile.txt_title_send_email_subject'}"
    message_params[:from] = (t "Emailer.email_from_name") + "<no-reply@letsimondecide.com>"
    LsdEmailer.lifeprofile(
      recipient,
      message_params,
      session[:user_id],
      session[:locale],
      session[:user_publicname],
      LsdUser.select(:login).find_by(id: session[:user_id])&.login
    ).deliver_later

    flash[:emailok] = "Email sent successfully"
    redirect_to lsd_lifeprofiles_path+"/show"
  end

  def decisionsummary
    recipient = params[:email][:to].split(",").map(&:to_s)

    email_params = email_params_for_decisionsummary
    email_params[:subject] = "#{session[:user_publicname]} #{t('section.Summary_Analytics.txt_title_send_email_subject')}"
    email_params[:from] = "#{t('Emailer.email_from_name')} <no-reply@letsimondecide.com>"
    tie_text = t("section.My_Decisions.txt_upps_tie")
    LsdEmailer.decisionsummary(
      recipient,
      email_params,
      session[:user_decision],
      session[:user_id],
      session[:user_publicname],
      session[:locale],
      tie_text,
      t("date.month_names"),
      t("Emailer.simonURL"),
      LsdUser.select(:login).find_by(id: session[:user_id])&.login
    ).deliver_later

    flash[:emailok] = "Email sent successfully"
    redirect_to lsd_decisions_path + "/show/decisionsummary"
  end

  def decisionactionplan
    recipient = Array.new
    emails_temp = params[:email][:to].split(",")
    for i in 0 .. emails_temp.size-1 do
        recipient.push(emails_temp[i].to_s)  # ["bill@microsoft.com", "steve@apple.com"]
    end

    email_params = email_params_for_decisionsummary
    email_params[:subject] = session[:user_publicname] +" #{t 'section.Action_Plan.txt_title_send_email_subject'}"
    email_params[:from] = (t "Emailer.email_from_name") + "<no-reply@letsimondecide.com>"
    LsdEmailer.decisionactionplan(
      recipient,
      email_params,
      session[:user_decision],
      session[:locale],
      t("date.month_names"),
      t("section.My_Decisions.txt_upps_tie"),
      LsdUser.select(:login).find_by(id: session[:user_id])&.login
    ).deliver_later

    flash[:emailok] = "Email sent successfully"

    redirect_to edit_lsd_decisionactionplan_path(session[:user_decision])
  end

  def sendquestionnaire
    message = mailer_message_params
    LsdEmailer.sendquestionnaire(message, session[:user_publicname], session[:user_login]).deliver_later
    render plain: "1"
  end

  def sendgemail
    recipient = params[:emailto].split(",").map(&:to_s)
    if session[:user_id]
      verify_user
      LsdEmailer.sendgemail(
        recipient,
        params[:message],
        session[:user_publicname],
        session[:user_login],
        t("bottombar.txt_generic_email_subject"),
        session[:locale]
      ).deliver_later

       flash[:notice] = "Email sent successfully"
    else
      LsdEmailer.sendgemail(
        recipient,
        params[:message],
        params[:gemailname],
        params[:gemailfrom],
        t("bottombar.txt_generic_email_subject"),
        I18n.locale
      ).deliver_later

       flash[:notice] = "Email sent successfully"
    end

    render plain: "1"
  end

  private

  def email_params_for_decisionsummary
    params.require(:email).permit(:to, :subject, :from, :fkmsg, :message)
  end

  def mailer_message_params
    params.require(:lsd_emailer).permit(:q1)
  end

  def verify_user
    check = LsdUser.check_session(session[:user_id], t("Emailer.simonURL"))
    if check != 0
      flash[:check_session] = 1
      redirect_to check
    end
  end
end
