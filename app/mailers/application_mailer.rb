class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch("MAILER_FROM", "TrackDays <no-reply@trackdays.ru>")
  layout "mailer"
end
