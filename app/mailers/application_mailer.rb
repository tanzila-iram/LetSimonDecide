class ApplicationMailer < ActionMailer::Base
  default from: "no-reply@letsimondecide.com"
  layout "mailer"

  private

   # Attach each of the given image files if they exist.
  # Missing files are skipped (and logged) instead of blowing up.
  def attach_inline_images(*filenames)
    filenames.each do |fname|
      path = Rails.root.join('app/assets/images', fname)
      if File.exist?(path)
        attachments.inline[fname] = File.read(path)
      else
        Rails.logger.warn "[Mailer] missing inline image: #{path}"
      end
    rescue => e
      Rails.logger.error "[Mailer] error attaching #{fname}: #{e.message}"
    end
  end

end
