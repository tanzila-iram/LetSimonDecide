class LsdSimonmessage < ActiveRecord::Base
  # Get the home message for the specified language
  def self.get_home_message(lang)
    column_exists = column_names.include?(lang.to_s)

    unless column_exists
      raise ActiveRecord::StatementInvalid, "Unknown column '#{lang}' in 'field list'"
    end

    message = select(:show, lang.to_sym).find_by(id: 1)
    if message
      { show: message.show, msg: message[lang.to_sym] }
    else
      nil
    end
  end
end
