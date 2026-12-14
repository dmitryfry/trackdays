class BookingController < ApplicationController
  def index
    @slots = SimulatorSlot.active
    @booking = SimBooking.new
    @date = resolved_booking_date(params[:date])
    @active_bookings = SimBooking.active.where(booking_date: @date).includes(:simulator_slot)
  end

  def create
    unless logged_in?
      return redirect_to login_path(return_to: booking_path), alert: "Бронь доступна после входа. Гостевой профиль не создаётся."
    end

    @booking = SimBooking.new(booking_params)
    @booking.user = current_user
    if @booking.save
      notice = "Заявка на бронирование принята. Статус появится в профиле. Оплата на стойке клуба."
      if @booking.customer_email.present?
        if ApplicationMailer.delivery_configured?
          BookingMailer.confirmation(@booking).deliver_later
        else
          notice = "Заявка на бронирование принята. Письмо не отправлено: почта не настроена. Оплата на стойке клуба."
        end
      end
      redirect_to booking_path, notice: notice
    else
      reload_index_for_error
      render :index, status: :unprocessable_entity
    end
  end

  def cancel
    @booking = SimBooking.find(params[:id])
    unless @booking.cancelable_by?(current_user)
      return redirect_to profile_path, alert: "Эту бронь нельзя отменить: она не ваша или сессия уже началась."
    end
    if @booking.update(status: "cancelled")
      redirect_to profile_path, notice: "Бронь на #{@booking.booking_date.strftime('%d.%m.%Y')} отменена."
    else
      redirect_to profile_path, alert: @booking.errors.full_messages.to_sentence
    end
  end

  private

  def resolved_booking_date(value)
    date = value.present? ? Date.iso8601(value.to_s) : Date.tomorrow
    date < Date.current ? Date.tomorrow : date
  rescue ArgumentError, TypeError
    @date_notice = "Дата не распознана. Показан ближайший день."
    Date.tomorrow
  end

  def reload_index_for_error
    @slots = SimulatorSlot.active
    @date = @booking.booking_date || Date.tomorrow
    @active_bookings = SimBooking.active.where(booking_date: @date).includes(:simulator_slot)
  end

  def booking_params
    params.require(:sim_booking).permit(
      :simulator_slot_id,
      :pilot_id,
      :customer_name,
      :customer_phone,
      :customer_email,
      :booking_date,
      :time_slot,
      :duration_hours,
      :with_instructor,
      :notes
    )
  end
end
