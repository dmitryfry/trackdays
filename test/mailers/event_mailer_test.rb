require "test_helper"

class EventMailerTest < ActionMailer::TestCase
  setup do
    @track = tracks(:one)
    @user = User.create!(name: "Участник", email: "member@example.com", password: "password123", role: "pilot")
    @event = Event.create!(track: @track, title: "Трек-день на Moscow Raceway", date: Date.tomorrow + 3, price_rub: 15000, kind: "track_day")
  end

  test "track day registration email goes to user" do
    mail = EventMailer.track_day_registration(@event, @user)
    assert_equal [@user.email], mail.to
    assert_match /Вы записаны на трек-день/, mail.subject
    assert_match @event.title, mail.body.encoded
  end
end
