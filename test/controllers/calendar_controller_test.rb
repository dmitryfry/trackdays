require "test_helper"

class CalendarControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get calendar_url
    assert_response :success
  end

  test "guest sees login link instead of registration button" do
    event = events(:one)
    get calendar_url
    assert_response :success
    assert_select "a[href=?]", login_path, minimum: 1
    assert_select "form[action=?]", event_register_path(event), count: 0
  end

  test "logged-in user sees registration button and registered badge" do
    user = User.create!(name: "Календарный Пилот", email: "calendar@example.com", password: "password123", role: "pilot")
    event = Event.create!(track: tracks(:one), title: "Будущий трек-день", date: Date.tomorrow + 10,
                          slots_total: 15, slots_booked: 2, kind: "track_day", status: "scheduled")
    post login_url, params: { email: user.email, password: "password123" }

    get calendar_url
    assert_response :success
    assert_select "form[action=?]", event_register_path(event), minimum: 1

    EventRegistration.create!(user: user, event: event)
    get calendar_url
    assert_response :success
    assert_select "span", text: /Вы записаны/, minimum: 1
  end
end
