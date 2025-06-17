class LsdMailer < ApplicationMailer
  default from: "#{I18n.t 'section.app_name'}" + "<no-reply@letsimondecide.com>"

  def welcome_email(user)
    @user = user
    @url = "#{root_url}activate/#{user.activationcode}" # Example activation link
    mail(to: @user.login, subject: "#{I18n.t 'Emailer.welcome.subject'}")
  end
end

