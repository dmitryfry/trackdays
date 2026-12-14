require "test_helper"

class EventRegistrationsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @track = tracks(:one)
    @event = Event.create!(track: @track, title: "Трек-день на Igora Drive", date: Date.tomorrow + 5,
                           slots_total: 20, slots_booked: 5, price_rub: 18000, kind: "track_day", status: "scheduled")
    @user = User.create!(name: "Записывающийся", email: "event-reg-flow@example.com", password: "password123", role: "pilot")
    @full_event = Event.create!(track: @track, title: "Полное событие", date: Date.tomorrow + 5,
                                slots_total: 10, slots_booked: 10, kind: "track_day", status: "scheduled")
    @past_event = Event.create!(track: @track, title: "Прошедшее событие", date: 2.days.ago.to_date,
                                kind: "track_day", status: "scheduled")
  end

  test "guest is redirected to login" do
    post event_register_url(@event)
    assert_redirected_to login_url
    assert_equal 0, EventRegistration.count
  end

  test "logged-in user registers and receives confirmation email" do
    post login_url, params: { email: @user.email, password: "password123" }

    assert_difference("EventRegistration.count") do
      perform_enqueued_jobs do
        post event_register_url(@event)
      end
    end

    assert_redirected_to calendar_path
    registration = EventRegistration.last
    assert_equal @user, registration.user
    assert_equal @event, registration.event
    assert_equal "active", registration.status

    mail = ActionMailer::Base.deliveries.find { |m| m.subject.include?("Вы записаны на трек-день") }
    assert_not_nil mail, "письмо о записи должно отправляться"
    assert_equal [@user.email], mail.to
  end

  test "repeated registration is rejected" do
    post login_url, params: { email: @user.email, password: "password123" }
    post event_register_url(@event)

    assert_no_difference("EventRegistration.count") do
      post event_register_url(@event)
    end
    assert_redirected_to calendar_path
    follow_redirect!
    assert_select "div", text: /уже записаны/
  end

  test "two users cannot both take the last slot" do
    event = Event.create!(track: @track, title: "Последний слот", date: Date.tomorrow,
                          slots_total: 1, slots_booked: 0, kind: "track_day", status: "scheduled")
    other = User.create!(name: "Второй", email: "event-reg-other@example.com", password: "password123", role: "pilot")

    post login_url, params: { email: @user.email, password: "password123" }
    post event_register_url(event)
    delete logout_url

    post login_url, params: { email: other.email, password: "password123" }
    assert_no_difference("EventRegistration.count") do
      post event_register_url(event)
    end

    assert_equal 1, event.event_registrations.active.count
    assert_equal 1, event.reload.occupied_slots
    assert_operator event.occupied_slots, :<=, event.slots_total
  end

  test "registration is blocked when slots are exhausted" do
    post login_url, params: { email: @user.email, password: "password123" }
    post event_register_url(@full_event)

    assert_redirected_to calendar_path
    assert_equal 0, EventRegistration.count
    follow_redirect!
    assert_select "div", text: /Запись закрыта/
  end

  test "past events cannot be registered" do
    post login_url, params: { email: @user.email, password: "password123" }
    post event_register_url(@past_event)

    assert_redirected_to calendar_path
    assert_equal 0, EventRegistration.count
  end

  test "user can cancel and register again" do
    post login_url, params: { email: @user.email, password: "password123" }
    post event_register_url(@event)

    delete event_unregister_url(@event)
    assert_redirected_to calendar_path
    registration = EventRegistration.find_by!(user: @user, event: @event)
    assert_equal "cancelled", registration.status

    post event_register_url(@event)
    registration.reload
    assert_equal "active", registration.status
  end
end
