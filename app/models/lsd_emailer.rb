class LsdEmailer < ApplicationMailer
    layout 'lsd_emailer'
  # Recommendation email to others
  def recommendOthers(recipient, subject, message, email_title, locale, username, from)
    @message = message
    @email_title = email_title
    @locale = locale
    @username = username
    @action = "recommend"

    mail(
      to: recipient,
      from: "#{from} <no-reply@letsimondecide.com>",
      subject: "#{username}, #{subject}"
    )
  end

  # Welcome email
  def welcome(recipient, recipient_login, recipient_pswd, activation_code, subject_txt, locale, from)
    @recipient_login = recipient_login
    @recipient_pswd = recipient_pswd
    @activation_code = activation_code
    @locale = locale

    mail(
      to: recipient,
      from: "#{from} <no-reply@letsimondecide.com>",
      reply_to: "support@letsimondecide.com",
      subject: subject_txt
    )
  end

  # Notify support about a new user
  def newusernotification(user_email)
    @user_email = user_email

    mail(
      to: "support@letsimondecide.com",
      subject: "LSD Nuevo Usuario se registró"
    )
  end

  def forgotpassword
    @recipient_login = params[:recipient_login]
    @recipient_pswd = params[:recipient_pswd]
    @subject = params[:subject_txt]
    @email_title = @subject
    @locale = params[:locale]
  
    mail(
      to: params[:recipient],
      from: "#{params[:from]} <support@letsimondecide.com>",
      subject: @subject,
      date: Time.zone.now
    )
  end

  # Send a questionnaire to support
  def sendquestionnaire(message, username, useremail)
    @message = message
    @username = username
    @useremail = useremail

    mail(
      to: "simon@letsimondecide.com",
      from: "Let Simon Decide <no-reply@letsimondecide.com>",
      subject: "SIMON Questionnaire: Your thoughts?"
    )
  end

  # Suggest a new decision topic
  def suggestdecision(decisionname, decisionobjective, useremail, flag, subject_txt, locale)
    @decisionname = decisionname
    @decisionobjective = decisionobjective
    @locale = locale
    @useremail = useremail
    @flag = flag == "0" ? "Usuario no registrado" : "Usuario registrado"

    mail(
      to: "support@letsimondecide.com",
      from: "no-reply@letsimondecide.com",
      subject: subject_txt
    )
  end

  # Contact Us email
  def contactus(username, useremail, msgsubject, message, subject_txt, locale)
    @username = username
    @useremail = useremail
    @message = message
    @locale = locale

    mail(
      to: "support@letsimondecide.com",
      from: "no-reply@letsimondecide.com",
      subject: subject_txt
    )
  end

  # Report abuse email
  def reportabuse(user, msgsubject, message)
    @username = user
    @message = message

    mail(
      to: "support@letsimondecide.com",
      bcc: "letsimondecide@amroodlabs.com",
      from: "no-reply@letsimondecide.com",
      subject: msgsubject
    )
  end

  # Send life profile email
  def lifeprofile(recipient, message_params, user_id, locale, username, replyto)
    @user_id = user_id
    @username = username
    @locale = locale
    @user_message = message_params[:fkmsg]

    # Retrieve user-specific records
    @g = LsdGoal.getresume_record(user_id)
    @cs = LsdCurrentsituation.getresume_record(user_id)
    @pt = LsdPersonalitytype.getresume_record(user_id)
    @fa = LsdFavoriteactivity.getresume_record(user_id)
    @ds = LsdDecisionstyle.getresume_record(user_id)

    @actual_personality_dominant = @pt&.pt_dominanttype
    @actual_personality_alternative = @pt&.pt_alternativetype

    @typedetails = {
      "chk_monkey" => %w[hlp_monkey_imaginative hlp_monkey_creative hlp_monkey_crafter hlp_monkey_performer],
      "chk_squirrel" => %w[hlp_squirrel_careful hlp_squirrel_orderly hlp_squirrel_reliable],
      "chk_elephant" => %w[hlp_elephant_analytical hlp_elephant_rational],
      "chk_lion" => %w[hlp_lion_gregarious hlp_lion_competitive],
      "chk_bear" => %w[hlp_bear_respectful hlp_bear_dependable],
      "chk_giraffe" => %w[hlp_giraffe_flexible hlp_giraffe_adventurous]
    }

    mail(
      to: replyto,
      bcc: recipient,
      from: message_params[:from],
      reply_to: replyto,
      subject: message_params[:subject]
    )
  end

  # send the decision summary
  def decisionsummary(recipient, message_params, decision, user_id, login, locale, tie_text, months, url_images, replyto, sent_at = Time.zone.now)
    @lsd_decision = LsdDecision.decisionresume(decision)
    @alternatives = LsdDecisionalternative.list_all(decision)
    @factors = LsdDecisionfactor.list_all(decision)
    @lsd_personality = LsdPersonalitytype.getresume_record(user_id)
    @lsd_decisionstyle = LsdDecisionstyle.getdecisionstyle(user_id)

    @user_login = login
    @decisionId = decision
    @simonBubbleSays = "summary_analytics"

    temp = @lsd_decision.d_creationdate.to_s(:db).split(" ")
    temp2 = temp[0].split("-")
    monthtemp = months

    if locale.to_s == "en-US"
      @decisionCreateDate = "#{monthtemp[temp2[1].to_i]} #{temp2[2]}th - #{temp2[0]}"
    else
      @decisionCreateDate = "#{monthtemp[temp2[1].to_i]} #{temp2[2]} - #{temp2[0]}"
    end

    # Initialize Hashes with default values
    @total = Hash.new(0)
    @name = Hash.new
    @factorsSort = Hash.new(0)
    @name_factor = Hash.new
    @importance_factor = Hash.new
    @factorsScore = Hash.new
    @lifematch = Hash.new
    @pointsofView = Hash.new

    # Populate alternative names
    @alternatives.each do |alternative|
      @total[alternative.id.to_s] = 0
      @name[alternative.id.to_s] = alternative.da_name
    end

    # Populate factor names and ids
    actualfactors = []
    @factors.each_with_index do |factor, i|
      @factorsSort[factor.id.to_s] = 0
      @name_factor[factor.id.to_s] = factor.df_name
      @importance_factor[factor.id.to_s] = factor.df_importance
      actualfactors << factor.id
    end

    @bestalternative = @lsd_decision.d_bestoption > 0 ? @name[@lsd_decision.d_bestoption.to_s] : "<span class=\"bold\">#{tie_text}</span>"
    @tools = @lsd_decision.d_selectedtools_text.split(",")

    LsdDecision.retrieveTotals(@total, @factorsSort, actualfactors, @importance_factor, @factorsScore, @lifematch, @pointsofView, @name, @decisionId, @tools)

    # Sort all scores
    @min_to_max = @total.sort_by { |_, v| v }

    # Best option percentage calculation
    @percentage = calculate_percentage(@min_to_max)

    # Bar size for display
    @max_bar_size = [ @min_to_max.last[1], 80 ].min

    # Calculate summary scores
    calculate_summary_scores(url_images)

    @selected_summary_analytics = 1
    @decision_profile = lsd_decisions_path("/#{decision}/edit")
    @fromdecisionsummary = 1
    @user_message = message_params[:fkmsg]
    @locale = locale
    @subject = message_params[:subject]
    @bcc = recipient
    @from = message_params[:from]
    @sent_on = sent_at
    @body = {}
    @headers["Reply-To"] = replyto
  end
  # send the action plan
  def decisionactionplan(recipient, message_params, decision, locale, month_names, txt_tie, replyto, sent_at = Time.zone.now)
    @lsd_decisionactionplans = LsdDecisionactionplan.find_by(lsd_decisions_id: decision)
    @lsd_decisionInfo = LsdDecision.getForActionPlan(decision)

    @bestalternative = @lsd_decisionInfo.d_bestoption == -1 ? "<span class=\"bold\">#{txt_tie}</span>" : @lsd_decisionInfo.da_name

    temp = @lsd_decisionInfo.d_creationdate.to_s(:db).split(" ")
    temp2 = temp[0].split("-")
    monthtemp = month_names

    @decisionCreateDate = locale.to_s == "en-US" ? "#{monthtemp[temp2[1].to_i]} #{temp2[2]}th - #{temp2[0]}" : "#{monthtemp[temp2[1].to_i]} #{temp2[2]} - #{temp2[0]}"

    # De-serialization using Ruby's built-in deserialization
    @all_what = LsdDecisionactionplan.deserialize(@lsd_decisionactionplans.ap_what)
    @all_when = LsdDecisionactionplan.deserialize(@lsd_decisionactionplans.ap_when)
    @all_who = LsdDecisionactionplan.deserialize(@lsd_decisionactionplans.ap_who)
    @all_status = LsdDecisionactionplan.deserialize(@lsd_decisionactionplans.ap_status)

    @fromdecisionsummary = 1
    @user_message = message_params[:message]
    @locale = locale
    @subject = message_params[:subject]
    @bcc = recipient
    @from = message_params[:from]
    @sent_on = sent_at
    @body = {}
    @headers["Reply-To"] = replyto
  end

  def sendgemail(recipient, message, username, useremail, subject, locale, sent_at = Time.zone.now)
    @bcc = recipient
    @message = message
    @locale = locale
    @subject = "#{username} #{subject}"
    @recipients = "simon@letsimondecide.com"
    @from = "Let Simon Decide<no-reply@letsimondecide.com>"
    @sent_on = sent_at
    @body = {}
    @headers["Reply-To"] = useremail
    @template_title = ""
  end

  # More methods can be updated similarly
  def sendchangepassword(recipient, recipient_login, recipient_pswd, subject_txt, locale, sent_at = Time.zone.now)
    @recipient_login = recipient_login
    @recipient_pswd = recipient_pswd
    @subject = subject_txt
    @email_title = @subject
    @locale = locale
    @recipients = recipient
    @from = "<no-reply@letsimondecide.com>"
    @sent_on = sent_at
    @body = {}
    @headers["Reply-To"] = "support@letsimondecide.com"
  end

  def reportabusecomment(public_name, user_login, decision_id, dc_name, dc_email, comment, sent_at = Time.zone.now)
    @public_name = public_name
    @user_login = user_login
    @decision_id = decision_id
    @dc_name = dc_name
    @dc_email = dc_email
    @comment = comment

    @recipients = "support@letsimondecide.com"
    @from = "<no-reply@letsimondecide.com>"
    @sent_on = sent_at
    @body = {}
  end

  private

  def calculate_percentage(min_to_max)
    return 0 if min_to_max.last[1] == 0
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
