module ApplicationHelper
  # Helper to calculate and format a "time ago" string
  #
  # @param time [Time] The time to compare against the current time
  # @param options [Hash] Optional parameters:
  #   - :start_date [Time] The starting point for comparison (defaults to now)
  #   - :date_format [Symbol] Format for dates beyond the threshold (default: :default)
  #
  # @return [String] A human-readable time ago string
  def timeago(time, options = {})
    start_date = options[:start_date] || Time.current
    date_format = options[:date_format] || :default
    delta_minutes = ((start_date.to_i - time.to_i) / 60).floor

    if delta_minutes.abs <= (8 * 7 * 24 * 60) # 8 weeks
      distance = distance_of_time_in_words(delta_minutes)
      if delta_minutes.negative?
        "#{distance} #{t('pages.Public_Decisions.txt_timeago_from_now')}"
      else
        "#{distance} #{t('pages.Public_Decisions.txt_timeago_ago')}"
      end
    else
      "#{t('pages.Public_Decisions.txt_timeago_on')} #{time.to_formatted_s(date_format)}"
    end
  end

  # Helper to calculate the human-readable difference in time in words
  #
  # @param minutes [Integer] The difference in time in minutes
  # @return [String] A human-readable time difference
  def distance_of_time_in_words(minutes)
    case minutes
    when ..0
      t('pages.Public_Decisions.txt_timeago_less_than_minute')
    when 1...50
      pluralize(minutes, t('pages.Public_Decisions.txt_timeago_minute'))
    when 50...90
      t('pages.Public_Decisions.txt_timeago_about_one_hour')
    when 90...1080
      "#{(minutes / 60).round} #{t('pages.Public_Decisions.txt_timeago_hours')}"
    when 1080...1440
      t('pages.Public_Decisions.txt_timeago_one_day')
    when 1440...2880
      t('pages.Public_Decisions.txt_timeago_about_one_day')
    else
      "#{(minutes / 1440).round} #{t('pages.Public_Decisions.txt_timeago_days')}"
    end
  end

  def smart_time_display(date)
    return 'N/A' if date.blank?
    
    days_diff = (Time.current - date.to_time).to_i / (24 * 60 * 60)
    
    if days_diff < 100
      "#{days_diff} days ago".html_safe
    else
      "on <br/>#{date.strftime('%Y-%m-%d')}".html_safe
    end
  end

  def formatted_selected_tools(tools)
    return unless tools.present?

    tool_mapping = {
      'chk_selectedtools_myscores' => 'My Scores',
      'chk_selectedtools_mylifematch' => 'My Life Match',
      'chk_selectedtools_mypointsofview' => 'My Points of View'
    }

    tools.split(',').map { |tool| tool_mapping[tool.strip] || tool }.join(', ')
  end
  
end
