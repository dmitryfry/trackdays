require "test_helper"

class BookingMailerTest < ActionMailer::TestCase
  setup do
    @slot = SimulatorSlot.create!(name: "Риг #1 — Fanatec DD2", specs: "DD2, sprint pedals", hourly_rate_rub: 1500)
    @booking = SimBooking.create!(
      simulator_slot: @slot,
      customer_name: "Тестовый Пилот",
      customer_phone: "+7 (900) 000-00-00",
      customer_email: "pilot@example.com",
      booking_date: Date.tomorrow,
      time_slot: "12:00 - 14:00",
      duration_hours: 2,
      with_instructor: true
    )
  end

  test "request received email goes to customer with booking details" do
    mail = BookingMailer.confirmation(@booking)
    assert_equal [@booking.customer_email], mail.to
    assert_match /Заявка на бронирование принята/, mail.subject
    assert_match @booking.customer_name, mail.body.encoded
    assert_match @slot.name, mail.body.encoded
    assert_match @booking.total_price_rub.to_s, mail.body.encoded
  end

  test "confirmed email goes to customer" do
    mail = BookingMailer.confirmed(@booking)
    assert_equal [@booking.customer_email], mail.to
    assert_match /Бронь подтверждена/, mail.subject
    assert_match @slot.name, mail.body.encoded
  end

  test "cancellation email goes to customer" do
    mail = BookingMailer.cancellation(@booking)
    assert_equal [@booking.customer_email], mail.to
    assert_match /отменена/, mail.subject
    assert_match @slot.name, mail.body.encoded
  end
end
