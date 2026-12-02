class BookingController < ApplicationController
  def index
    @slots = SimulatorSlot.active
    @booking = SimBooking.new
    @date = params[:date].present? ? Date.parse(params[:date]) : Date.tomorrow
    @date = Date.tomorrow if @date < Date.current
    @active_bookings = SimBooking.active.where(booking_date: @date).includes(:simulator_slot)
  end

  def create
    @booking = SimBooking.new(booking_params)
    @booking.user = current_user if logged_in?
    if @booking.save
      BookingMailer.confirmation(@booking).deliver_later if @booking.customer_email.present?
      redirect_to booking_path, notice: "Заявка на бронирование принята! Мы подтвердим её в клубе — следите за статусом в профиле."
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
    @booking.update!(status: "cancelled")
    redirect_to profile_path, notice: "Бронь на #{@booking.booking_date.strftime('%d.%m.%Y')} отменена."
  end

  private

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
