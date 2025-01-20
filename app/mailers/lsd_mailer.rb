class LsdMailer < ApplicationMailer
  default from: 'no-reply@letsimondecide.com'

  def welcome_email(user)
    @user = user
    @url = "#{root_url}activate/#{user.activationcode}" # Example activation link
    mail(to: @user.login, subject: 'Welcome to Let Simon Decide')
  end
end

