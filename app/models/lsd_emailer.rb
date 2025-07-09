# app/mailers/lsd_emailer.rb
class LsdEmailer < ApplicationMailer
  layout "lsd_emailer"

  # Recommendation email to others
  def recommendOthers(recipient, subject, message, email_title, locale, username, from)
    I18n.locale = locale
    @message     = message
    @email_title = email_title
    @username    = username

    attach_common_images
     
    %w[state help get act].each do |name|
      attachments.inline["#{name}.jpg"] = File.read(Rails.root.join("app/assets/images/email_icono_#{name}.jpg"))
    end

    mail(to: recipient,
         from: "#{t('Emailer.email_from_name')} <no-reply@letsimondecide.com>",
         subject: "#{username}, #{subject}") do |format|
      format.html   # render recommendOthers.html.erb
      # NOTE: we omit format.text, so no .text.erb is required
    end
  end

  

  # Welcome email
  def welcome(recipient, recipient_login, recipient_pswd, activation_code, subject_txt, locale, from)
    I18n.locale      = locale
    @recipient_login = recipient_login
    @recipient_pswd  = recipient_pswd
    @activation_code = activation_code

    attach_common_images
    mail(
      to:       recipient,
      from:     "#{t('Emailer.email_from_name')} <no-reply@letsimondecide.com>",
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

    attach_common_images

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

    attach_common_images

    mail(
      to:       "simon@letsimondecide.com",
      from:     "#{t('Emailer.email_from_name')} <no-reply@letsimondecide.com>",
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

    attach_common_images

    mail(
      to:       "support@letsimondecide.com",
      from:     "#{t('Emailer.email_from_name')} <no-reply@letsimondecide.com>",
      subject:  subject_txt,
      reply_to: useremail
    )
  end

  # Contact Us email
  def contactus(username, useremail, msgsubject, message, subject_txt, locale)
    I18n.locale = locale
    @username   = username
    @message    = message

    attach_common_images

    mail(
      to:       "support@letsimondecide.com",
      from:     "#{t('Emailer.email_from_name')} <no-reply@letsimondecide.com>",
      subject:  subject_txt,
      reply_to: useremail
    )
  end

  # Report abuse email
  def reportabuse(user, msgsubject, message)
    I18n.locale = I18n.locale
    @username   = user
    @message    = message

    attach_common_images

    mail(
      to:       "support@letsimondecide.com",
      bcc:      "letsimondecide@amroodlabs.com",
      from:     "#{t('Emailer.email_from_name')} <no-reply@letsimondecide.com>",
      subject:  msgsubject
    )
  end

  # Send life profile email
  def lifeprofile(recipient, message_params, user_id, locale, username, replyto)
    I18n.locale   = locale
    @user_id      = user_id
    @user_public_name = username
    @help = "lifeprofile_summary"
    @user_message = message_params[:fkmsg]

    # Retrieve user-specific records
    @g  = LsdGoal.getresume_record(user_id)
    @cs = LsdCurrentsituation.getresume_record(user_id)
    @pt = LsdPersonalitytype.getresume_record(user_id)
    @fa = LsdFavoriteactivity.getresume_record(user_id)
    @ds = LsdDecisionstyle.getresume_record(user_id)

    @actual_personality_dominant    = @pt.pt_dominanttype
    @actual_personality_alternative = @pt.pt_alternativetype

    attach_common_images
    attach_all_lifeprofile_images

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
  #

  def decisionsummary(recipient, message_params, decision_id, user_id, login, locale, tie_text, months, url_images, replyto, sent_at = Time.current)
    # ─ Expose view/layout values
    @subject    = message_params[:subject]
    @message    = message_params[:message]
    @months     = months
    @url_images = url_images
    @user_login = login
  
    # ─ Load core data
    @lsd_decision      = LsdDecision.decisionresume(decision_id)
    @alternatives      = LsdDecisionalternative.list_all(decision_id)
    @factors           = LsdDecisionfactor.list_all(decision_id)
    @lsd_personality   = LsdPersonalitytype.getresume_record(user_id)
    @lsd_decisionstyle = LsdDecisionstyle.getdecisionstyle(user_id)
  
    # ─ Format created date
    cd         = @lsd_decision.d_creationdate.to_date
    month_name = (months[cd.month] || '')
    suffix     = locale.to_s == 'en-US' ? 'th' : ''
    @created_on = "#{month_name} #{cd.day}#{suffix} – #{cd.year}"
  
    # ─ Prepare numeric hashes
    @total             = Hash.new(0.0)
    @factorsSort       = Hash.new(0.0)
    @importance_factor = Hash.new(0.0)
    @factorsScore      = Hash.new(0.0)
    @lifematch         = Hash.new(0.0)
    @pointsofView      = Hash.new(0.0)
  
    # ─ Seed totals & names by alternative
    @name = {}
    @alternatives.each do |alt|
      key        = alt.id.to_s
      @total[key] = 0.0
      @name[key]  = alt.da_name
    end
  
    # ─ Seed factor importances
    actual_factors = @factors.map do |f|
      fid                    = f.id.to_s
      @factorsSort[fid]      = 0.0
      @importance_factor[fid] = f.df_importance.to_f
      fid
    end
  
    # ─ Best alternative label
    bo = @lsd_decision.d_bestoption
    @bestalternative = bo.positive? ? @name[bo.to_s] : "<span class='bold'>#{tie_text}</span>"
  
    # ─ Which tools were selected?
    @tools = @lsd_decision.d_selectedtools_text.to_s.split(',')
  
    # ─ Hidden-tools (for template)
    @hidden_tools = {}
    LsdDecision.hide_tools(decision_id, @hidden_tools)
  
    # ─ Run model calculations
    LsdDecision.retrieveTotals(
      @total,
      @factorsSort,
      actual_factors,
      @importance_factor,
      @factorsScore,
      @lifematch,
      @pointsofView,
      @name,
      decision_id,
      @tools
    )
  
    # ─ Sort overall totals
    @min_to_max = @total.sort_by { |_k, v| v.to_f }
    @min_to_max = @min_to_max.presence || [['', 0.0]]
  
    # ─ Percentage gap
    top    = @min_to_max.last[1].to_f
    second = @min_to_max[-2][1].to_f rescue 0.0
    @percentaje = if top.zero?
                    0
                   elsif second.zero?
                    100
                   else
                    (((top/second)-1)*100).round
                   end
  
    # ─ Bar settings
    @dividedby       = top.zero? ? 1.0 : top
    @max_bar_size    = 80.0
    @max_bar_size_new= [top, @max_bar_size].min
  
    # ─ Initialize summary arrays
    @total_scores  = Array.new(3, 0.0)
    @star_scores   = []
    @total_life    = Array.new(3, 0.0)
    @star_life     = []
    @total_points  = Array.new(3, 0.0)
    @star_points   = []
  
   # ─ Calculate "My Scores" summary
    if @tools.include?('chk_selectedtools_myscores') && @factorsSort.any? && @factorsScore.any?
      
      # ─ **FIXED**: Re-run retrieveTotals with proper initialization to get detailed scores
      # Initialize @factorsSort properly to match web method behavior
      @factorsSort = Hash.new(0.0)
      
      # Initialize factor entries (same as web method)
      @factors.each do |factor|
        @factorsSort["#{factor.id}"] = 0.0
      end
      
      # Re-run retrieveTotals to populate detailed alternative-factor combinations
      actual_factors = @factors.map(&:id)
      LsdDecision.retrieveTotals(
        @total,
        @factorsSort,
        actual_factors,
        @importance_factor,
        @factorsScore,
        @lifematch,
        @pointsofView,
        @name,
        decision_id,
        @tools
      )
      
      # Now calculate summary scores
      LsdDecision.calculateSummaryScores(
        @total_scores,
        @star_scores,
        @min_to_max,
        @factorsScore,
        @factorsSort,
        url_images
      )
  
      @hidden_tools['hide_scores'] = 0
    end
  
    # ─ Calculate “Life Match” summary
    if @tools.include?('chk_selectedtools_mylifematch') && @lifematch.any?
      LsdDecision.calculateSummaryLifeMatch(
        @total_life,
        @star_life,
        @min_to_max,
        @lifematch,
        url_images
      )
      @hidden_tools['hide_lifematch'] = 0
    end
  
    # ─ Calculate “Points of View” summary
    if @tools.include?('chk_selectedtools_mypointsofview') && @pointsofView.any?
      LsdDecision.calculateSummaryPointsofView(
        @total_points,
        @star_points,
        @min_to_max,
        @pointsofView,
        url_images
      )
      @hidden_tools['hide_pointofview'] = 0
    end
  
    # ─ Inline attachments
    attach_common_images
    attach_inline_images(
      # stars
      'medium_red_star.gif',
      'medium_white_star.gif',
      'small_red_star.gif',
      # bar
      'Line_table.jpg',
      # tool icons
      'icon-chk_selectedtools_myscores.gif',
      'icon-chk_selectedtools_mylifematch.gif',
      'icon-chk_selectedtools_mypointsofview.gif',
      # menu icons
      'icon-my-life-match-medium.gif',
      'icon-my-scores-medium.gif',
      'icon-my-points-of-view-medium.gif',
      # personality/style
      "icon-small-#{@lsd_personality.pt_dominanttype}.gif",
      "icon-small-#{@lsd_personality.pt_alternativetype}.gif",
      "icon-small-#{@lsd_decisionstyle}.gif",
      # numbered icons
      *(@factors.map.with_index(1) { |_f, i| "icon#{i}-small.gif" }),
      *(@alternatives.map.with_index(1) { |_f, i| "icon#{i}-small.gif" })
    )
  
    # ─ Send!
    mail(
      to:       replyto,
      bcc:      recipient,
      from:     message_params[:from],
      reply_to: replyto,
      subject:  @subject,
      date:     sent_at
    )
  end


  # Send the action plan
  def decisionactionplan(recipient, message_params, decision, locale, month_names, txt_tie, replyto, sent_at = Time.zone.now)
    I18n.locale             = locale
    @lsd_decisionactionplans = LsdDecisionactionplan.find_by(lsd_decisions_id: decision)
    @lsd_decisionInfo       = LsdDecision.getForActionPlan(decision)
   

  
    dt = @lsd_decisionInfo.d_creationdate
  # use dt.strftime or correct month_names lookup
  @decisionCreateDate = dt.strftime("%B %-d, %Y")

 
 @bestalternative =
 if @lsd_decisionInfo.d_bestoption == -1
   # tie case
   "<span class=\"bold\">#{ txt_tie }</span>".html_safe
 else
   # use the joined alternative name (da_name)
   @lsd_decisionInfo.da_name
 end

  
    @user_message = message_params[:message]
    @all_what    = LsdDecisionactionplan.deserialize(@lsd_decisionactionplans.ap_what)
    @all_when    = LsdDecisionactionplan.deserialize(@lsd_decisionactionplans.ap_when)
    @all_who     = LsdDecisionactionplan.deserialize(@lsd_decisionactionplans.ap_who)
    @all_status  = LsdDecisionactionplan.deserialize(@lsd_decisionactionplans.ap_status)
  
    attach_common_images
  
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

    attach_common_images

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
    attach_common_images

    mail(
      to:       recipient,
      from:     "#{t('Emailer.email_from_name')} <no-reply@letsimondecide.com>",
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

    attach_common_images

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
    @tools = @lsd_decision.d_selectedtools_text.split ","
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

  def attach_common_images
    image_files = %w[
      email_header.jpg
      email_title.jpg
      email_icono.jpg
    ]

    image_files.each do |filename|
      attachments.inline[filename] = File.read(Rails.root.join("app/assets/images/#{filename}"))
    end
  end

  def attach_lifeprofile_images
    # Images specific to the lifeprofile template
    lifeprofile_images = %w[
      email_top.gif
      icon-small-copa.gif
      icon-small-calendar.gif
      icon-small-activities.gif
      email_end.gif
    ]
    
    # Dynamic personality type images
    if @pt.present?
      lifeprofile_images << "icon-small-#{@pt.pt_dominanttype}.gif"
      lifeprofile_images << "icon-small-#{@pt.pt_alternativetype}.gif"
    end
    
    # Dynamic decision style image
    if @ds.present?
      lifeprofile_images << "icon-small-#{@ds.ds_style}.gif"
    end
    
    attach_images(lifeprofile_images)
  end
  
  def attach_all_lifeprofile_images
    # Attach both common and lifeprofile-specific images
    
    attach_lifeprofile_images
  end
  
  def attach_images(image_list)
    image_list.uniq.each do |filename|
      file_path = Rails.root.join("app/assets/images/#{filename}")
      
      if File.exist?(file_path)
        attachments.inline[filename] = File.read(file_path)
      else
        Rails.logger.warn "Email image not found: #{filename}"
      end
    end
  end
  
  # Alternative: More flexible method that accepts specific images
  def attach_email_images(*image_names)
    attach_images(image_names.flatten)
  end

end
