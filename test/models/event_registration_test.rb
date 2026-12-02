require "test_helper"

class EventRegistrationTest < ActiveSupport::TestCase
  setup do
    @user = User.create!(name: "Регистрируемый", email: "event-reg@example.com", password: "password123", role: "pilot")
    @event = events(:one)
    @event.update!(date: Date.tomorrow + 5)
  end

  test "active registration is valid and default status is active" do
    registration = EventRegistration.create!(user: @user, event: @event)
    assert registration.active?
    assert_equal "active", registration.status
  end

  test "one active registration per user and event" do
    EventRegistration.create!(user: @user, event: @event)
    duplicate = EventRegistration.new(user: @user, event: @event)
    assert_not duplicate.valid?
  end

  test "rejects unknown status" do
    registration = EventRegistration.new(user: @user, event: @event, status: "frozen")
    assert_not registration.valid?
  end

  test "event helpers compute availability from internal registrations" do
    event = @event
    event.update!(slots_total: 10, slots_booked: 3)

    assert_equal 3, event.occupied_slots
    assert_equal 7, event.available_slots
    assert event.slots_available?
    assert event.registration_open?

    EventRegistration.create!(user: @user, event: event)
    EventRegistration.create!(user: User.create!(name: "Второй", email: "reg2@example.com", password: "password123", role: "pilot"), event: event)

    assert_equal 5, event.occupied_slots
    assert_equal 5, event.available_slots

    event.update!(slots_booked: 10)
    assert_equal 0, event.available_slots
    assert_not event.slots_available?
    assert_not event.registration_open?
  end

  test "past events are not open for registration" do
    @event.update!(date: 3.days.ago.to_date)
    assert_not @event.registration_open?
  end
end
