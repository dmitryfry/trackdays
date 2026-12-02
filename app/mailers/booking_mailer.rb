class BookingMailer < ApplicationMailer
  def confirmation(booking)
    @booking = booking
    @slot = booking.simulator_slot
    mail(
      to: booking.customer_email,
      subject: "Бронь симулятора подтверждена — #{booking.booking_date.strftime('%d.%m.%Y')}, #{booking.time_slot}"
    )
  end

  def cancellation(booking)
    @booking = booking
    @slot = booking.simulator_slot
    mail(
      to: booking.customer_email,
      subject: "Бронь симулятора отменена — #{booking.booking_date.strftime('%d.%m.%Y')}"
    )
  end
end
