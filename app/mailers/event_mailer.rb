class EventMailer < ApplicationMailer
  # Триггер появится с внутренней записью на трек-день (Redmine #160)
  def track_day_registration(event, user)
    @event = event
    @user = user
    mail(to: user.email, subject: "Вы записаны на трек-день: #{@event.title}")
  end
end
