class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch("MAIL_FROM", "helpdesk@example.com")
  layout "mailer"

  # The record was deleted before the job ran, so there is nothing left to say.
  rescue_from ActiveJob::DeserializationError do |error|
    Rails.logger.info "Skipping email: #{error.message}"
  end
end
