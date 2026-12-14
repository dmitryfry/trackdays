require "test_helper"

class CalendarControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get calendar_url
    assert_response :success
  end

  test "guest sees login link instead of registration button" do
    event = Event.create!(track: tracks(:one), title: "Открытый трек-день", date: Date.tomorrow + 3,
                          slots_total: 10, slots_booked: 1, kind: "track_day", status: "scheduled",
                          source_url: "https://example.com/organizer")
    get calendar_url
    assert_response :success
    assert_select "a[href=?]", login_path(return_to: calendar_path), minimum: 1
    assert_select "a[href=?]", "https://example.com/organizer", text: "Сайт организатора"
    assert_select "form[action=?]", event_register_path(event), count: 0
    assert_select "span", text: "Событие прошло", minimum: 1
  end

  test "track filter narrows the event list" do
    Event.create!(track: tracks(:one), title: "Событие первой трассы", date: Date.tomorrow,
                  kind: "track_day", status: "scheduled")
    Event.create!(track: tracks(:two), title: "Событие второй трассы", date: Date.tomorrow,
                  kind: "track_day", status: "scheduled")

    get calendar_url(track_id: tracks(:one).id)
    assert_response :success
    assert_select "h2", text: "Событие первой трассы"
    assert_select "h2", text: "Событие второй трассы", count: 0
  end

  test "full and past events have no registration button" do
    full = Event.create!(track: tracks(:one), title: "Заполненный день", date: Date.tomorrow,
                         slots_total: 2, slots_booked: 2, kind: "track_day", status: "scheduled")
    get calendar_url
    assert_select "span", text: "Мест нет", minimum: 1
    assert_select "form[action=?]", event_register_path(full), count: 0
    assert_select "a[href=?]", login_path(return_to: calendar_path), count: 0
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
