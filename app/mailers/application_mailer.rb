class ApplicationMailer < ActionMailer::Base
  default from: Rails.configuration.x.default_mail_from
  layout "mailer"
end
