# app/mailers/lsd_emailer.rb
class LsdEmailer < ApplicationMailer
  layout "lsd_emailer"

  # Recommendation email to others
  def recommendOthers(recipient, subject, message, email_title, locale, username, from)
    I18n.locale = locale
    @message     = message
    @email_title = email_title
    @username    = username

    mail(
      to:      recipient,
      from:    "#{from} <no-reply@letsimondecide.com>",
      subject: "#{username}, #{subject}"
    )
  end

  # Welcome email
  def welcome(recipient, recipient_login, recipient_pswd, activation_code, subject_txt, locale, from)
    I18n.locale      = locale
    @recipient_login = recipient_login
    @recipient_pswd  = recipient_pswd
    @activation_code = activation_code

    mail(
      to:       recipient,
      from:     "#{from} <no-reply@letsimondecide.com>",
      reply_to: "support@letsimondecide.com",
      subject:  subject_txt
    )
  end

  # Notify support about a new user
  def newusernotification(user_email)
    mail(
      to:      "support@letsimondecide.com",
      subject: "LSD Nuevo Usuario se registró"
    )
  end

  # Forgot Password email
  def forgotpassword(recipient:, recipient_login:, recipient_pswd:, subject_txt:, locale:, from:)
    I18n.locale      = locale
    @recipient_login = recipient_login
    @recipient_pswd  = recipient_pswd

    mail(
      to:      recipient,
      from:    "#{from} <support@letsimondecide.com>",
      subject: subject_txt,
      date:    Time.zone.now
    )
  end

  # Send a questionnaire to support
  def sendquestionnaire(message, username, useremail)
    I18n.locale = I18n.locale
    @message    = message
    @username   = username

    mail(
      to:       "simon@letsimondecide.com",
      from:     "Let Simon Decide <no-reply@letsimondecide.com>",
      subject:  "SIMON Questionnaire: Your thoughts?",
      reply_to: useremail
    )
  end

  # Suggest a new decision topic
  def suggestdecision(decisionname, decisionobjective, useremail, flag, subject_txt, locale)
    I18n.locale        = locale
    @decisionname      = decisionname
    @decisionobjective = decisionobjective
    @flag              = flag == "0" ? "Usuario no registrado" : "Usuario registrado"

    mail(
      to:       "support@letsimondecide.com",
      from:     "no-reply@letsimondecide.com",
      subject:  subject_txt,
      reply_to: useremail
    )
  end

  # Contact Us email
  def contactus(username, useremail, msgsubject, message, subject_txt, locale)
    I18n.locale = locale
    @username   = username
    @message    = message

    mail(
      to:       "support@letsimondecide.com",
      from:     "no-reply@letsimondecide.com",
      subject:  subject_txt,
      reply_to: useremail
    )
  end

  # Report abuse email
  def reportabuse(user, msgsubject, message)
    I18n.locale = I18n.locale
    @username   = user
    @message    = message

    mail(
      to:       "support@letsimondecide.com",
      bcc:      "letsimondecide@amroodlabs.com",
      from:     "no-reply@letsimondecide.com",
      subject:  msgsubject
    )
  end

  # Send life profile email
  def lifeprofile(recipient, message_params, user_id, locale, username, replyto)
    I18n.locale   = locale
    @user_id      = user_id
    @username     = username
    @user_message = message_params[:fkmsg]

    # Retrieve user-specific records
    @g  = LsdGoal.getresume_record(user_id)
    @cs = LsdCurrentsituation.getresume_record(user_id)
    @pt = LsdPersonalitytype.getresume_record(user_id)
    @fa = LsdFavoriteactivity.getresume_record(user_id)
    @ds = LsdDecisionstyle.getresume_record(user_id)

    @actual_personality_dominant    = @pt&.pt_dominanttype
    @actual_personality_alternative = @pt&.pt_alternativetype

    @typedetails = {
      "chk_monkey"   => %w[hlp_monkey_imaginative hlp_monkey_creative hlp_monkey_crafter hlp_monkey_performer],
      "chk_squirrel" => %w[hlp_squirrel_careful hlp_squirrel_orderly hlp_squirrel_reliable],
      "chk_elephant" => %w[hlp_elephant_analytical hlp_elephant_rational],
      "chk_lion"     => %w[hlp_lion_gregarious hlp_lion_competitive],
      "chk_bear"     => %w[hlp_bear_respectful hlp_bear_dependable],
      "chk_giraffe"  => %w[hlp_giraffe_flexible hlp_giraffe_adventurous]
    }

    mail(
      to:       replyto,
      bcc:      recipient,
      from:     message_params[:from],
      reply_to: replyto,
      subject:  message_params[:subject]
    )
  end

  # Send the decision summary
  def decisionsummary(recipient, message_params, decision, user_id, login, locale, tie_text, months, url_images, replyto, sent_at = Time.zone.now)
    I18n.locale        = locale
    @lsd_decision     = LsdDecision.decisionresume(decision)
    @alternatives     = LsdDecisionalternative.list_all(decision)
    @factors          = LsdDecisionfactor.list_all(decision)
    @lsd_personality  = LsdPersonalitytype.getresume_record(user_id)
    @lsd_decisionstyle= LsdDecisionstyle.getdecisionstyle(user_id)

    # build your data for the view
    calculate_summary_scores(url_images)

    mail(
      to:       replyto,
      bcc:      recipient,
      from:     message_params[:from],
      reply_to: replyto,
      subject:  message_params[:subject],
      date:     sent_at
    )
  end

  # Send the action plan
  def decisionactionplan(recipient, message_params, decision, locale, month_names, txt_tie, replyto, sent_at = Time.zone.now)
    I18n.locale             = locale
    @lsd_decisionactionplans= LsdDecisionactionplan.find_by(lsd_decisions_id: decision)
    @lsd_decisionInfo       = LsdDecision.getForActionPlan(decision)

    # Deserialize and build view data
    @all_what   = LsdDecisionactionplan.deserialize(@lsd_decisionactionplans.ap_what)
    @all_when   = LsdDecisionactionplan.deserialize(@lsd_decisionactionplans.ap_when)
    @all_who    = LsdDecisionactionplan.deserialize(@lsd_decisionactionplans.ap_who)
    @all_status = LsdDecisionactionplan.deserialize(@lsd_decisionactionplans.ap_status)

    mail(
      to:       replyto,
      bcc:      recipient,
      from:     message_params[:from],
      reply_to: replyto,
      subject:  message_params[:subject],
      date:     sent_at
    )
  end

  # Generic email
  def sendgemail(recipient, message, username, useremail, subject, locale, sent_at = Time.zone.now)
    I18n.locale = locale
    @message    = message

    mail(
      to:       "simon@letsimondecide.com",
      bcc:      recipient,
      from:     "Let Simon Decide <no-reply@letsimondecide.com>",
      subject:  "#{username} #{subject}",
      date:     sent_at,
      reply_to: useremail
    )
  end

  # Change password notification
  def sendchangepassword(recipient, recipient_login, recipient_pswd, subject_txt, locale, sent_at = Time.zone.now)
    I18n.locale      = locale
    @recipient_login = recipient_login
    @recipient_pswd  = recipient_pswd

    mail(
      to:       recipient,
      from:     "<no-reply@letsimondecide.com>",
      subject:  subject_txt,
      date:     sent_at,
      reply_to: "support@letsimondecide.com"
    )
  end

  # Abuse comment notification
  def reportabusecomment(public_name, user_login, decision_id, dc_name, dc_email, comment, sent_at = Time.zone.now)
    I18n.locale   = I18n.locale
    @public_name = public_name
    @user_login  = user_login
    @decision_id = decision_id
    @dc_name     = dc_name
    @comment     = comment

    mail(
      to:       "support@letsimondecide.com",
      from:     "<no-reply@letsimondecide.com>",
      subject:  "New comment on decision ##{decision_id}",
      date:     sent_at,
      reply_to: dc_email
    )
  end

  private

  def calculate_percentage(min_to_max)
    return 0   if min_to_max.last[1] == 0
    return 100 if min_to_max[-2][1] == 0

    (((min_to_max.last[1].to_f / min_to_max[-2][1].to_f) - 1) * 100).round
  end

  def calculate_summary_scores(url_images)
    @total_scores = Array.new(3, 0)
    @star_scores = []
    if @tools.include?("chk_selectedtools_myscores") && @factorsSort.any? && @factorsScore.any?
      LsdDecision.calculateSummaryScores(@total_scores, @star_scores, @min_to_max, @factorsScore, @factorsSort, url_images)
    end

    @total_life = Array.new(3, 0)
    @star_life = []
    if @tools.include?("chk_selectedtools_mylifematch")
      LsdDecision.calculateSummaryLifeMatch(@total_life, @star_life, @min_to_max, @lifematch, url_images)
    end

    @total_points = Array.new(3, 0)
    @star_points = []
    if @tools.include?("chk_selectedtools_mypointsofview")
      LsdDecision.calculateSummaryPointsofView(@total_points, @star_points, @min_to_max, @pointsofView, url_images)
    end
  end
end
