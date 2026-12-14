require "test_helper"

class SimBookingTest < ActiveSupport::TestCase
  setup do
    @slot = SimulatorSlot.create!(name: "Риг для пересечений", specs: "DD2", hourly_rate_rub: 1500)
    @base = {
      simulator_slot: @slot,
      customer_name: "Пилот",
      customer_phone: "+7 (900) 000-00-00",
      booking_date: Date.tomorrow
    }
  end

  test "default status is pending" do
    booking = SimBooking.create!(@base.merge(time_slot: "12:00 - 14:00", duration_hours: 2))
    assert booking.pending?
  end

  test "overlapping booking on same slot is rejected" do
    SimBooking.create!(@base.merge(time_slot: "12:00 - 14:00", duration_hours: 3))
    # первая бронь с 3 часами занимает 12:00–15:00, окно 14:00–16:00 пересекается
    overlapping = SimBooking.new(@base.merge(time_slot: "14:00 - 16:00", duration_hours: 2))
    assert_not overlapping.valid?
    assert overlapping.errors[:time_slot].any?
  end

  test "partially overlapping start is rejected" do
    SimBooking.create!(@base.merge(time_slot: "12:00 - 14:00", duration_hours: 4))
    # следующее окно начинается в 14:00, но первая бронь идёт до 16:00
    clash = SimBooking.new(@base.merge(time_slot: "14:00 - 16:00", duration_hours: 2))
    assert_not clash.valid?
  end

  test "occupancy window follows the validated interval" do
    booking = SimBooking.create!(@base.merge(time_slot: "12:00 - 14:00", duration_hours: 2))
    assert booking.covers_window?("12:00 - 14:00")
    assert_not booking.covers_window?("14:00 - 16:00")
    assert_equal "12:00–14:00", booking.occupied_interval_label

    long = SimBooking.create!(@base.merge(time_slot: "16:00 - 18:00", duration_hours: 3))
    assert long.covers_window?("16:00 - 18:00")
    assert long.covers_window?("18:00 - 20:00")
    assert_not long.covers_window?("20:00 - 22:00")
  end

  test "adjacent non-overlapping bookings are allowed" do
    SimBooking.create!(@base.merge(time_slot: "12:00 - 14:00", duration_hours: 2))
    # 12:00+2ч = 14:00 — вторая бронь начинается ровно на окончание первой
    adjacent = SimBooking.new(@base.merge(time_slot: "14:00 - 16:00", duration_hours: 2))
    assert adjacent.valid?
  end

  test "same interval on another slot is allowed" do
    other_slot = SimulatorSlot.create!(name: "Второй риг", specs: "SC2", hourly_rate_rub: 1800)
    SimBooking.create!(@base.merge(time_slot: "12:00 - 14:00", duration_hours: 2))
    booking = SimBooking.new(@base.merge(simulator_slot: other_slot, time_slot: "12:00 - 14:00", duration_hours: 2))
    assert booking.valid?
  end

  test "cancelling an overlapping booking is allowed" do
    SimBooking.create!(@base.merge(time_slot: "12:00 - 14:00", duration_hours: 4))
    clash = SimBooking.create!(@base.merge(time_slot: "16:00 - 18:00", duration_hours: 2))
    clash.update_columns(time_slot: "12:00 - 14:00", duration_hours: 2)

    assert clash.update(status: "cancelled")
    assert clash.cancelled?
  end

  test "cancelled booking does not block the slot" do
    SimBooking.create!(@base.merge(time_slot: "12:00 - 14:00", duration_hours: 2, status: "cancelled"))
    booking = SimBooking.new(@base.merge(time_slot: "12:00 - 14:00", duration_hours: 2))
    assert booking.valid?
  end

  test "past dates are rejected" do
    booking = SimBooking.new(@base.merge(time_slot: "12:00 - 14:00", duration_hours: 2, booking_date: Date.yesterday))
    assert_not booking.valid?
    assert booking.errors[:booking_date].any?
  end

  test "cancelable_by? only for owner before session start" do
    user = User.create!(name: "Владелец брони", email: "booking-owner@example.com", password: "password123", role: "pilot")
    booking = SimBooking.create!(@base.merge(time_slot: "12:00 - 14:00", duration_hours: 2, user: user))
    assert booking.cancelable_by?(user)
    assert_not booking.cancelable_by?(nil)
    assert_not booking.cancelable_by?(User.new)

    booking.update!(status: "cancelled")
    assert_not booking.cancelable_by?(user)
  end
end
