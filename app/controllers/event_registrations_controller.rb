class EventRegistrationsController < ApplicationController
  before_action :require_user
  before_action :set_event

  def create
    case @event.register!(current_user)
    when :already
      redirect_to calendar_path, alert: "Вы уже записаны на это событие."
    when :closed
      redirect_to calendar_path, alert: "Запись закрыта: мест нет или событие уже прошло."
    else
      EventMailer.track_day_registration(@event, current_user).deliver_later
      redirect_to calendar_path, notice: "Вы записаны на «#{@event.title}»!"
    end
  end

  def destroy
    registration = EventRegistration.find_by(user: current_user, event: @event, status: "active")
    if registration&.update(status: "cancelled")
      redirect_back fallback_location: calendar_path, notice: "Запись на «#{@event.title}» отменена."
    elsif registration
      redirect_back fallback_location: calendar_path, alert: registration.errors.full_messages.to_sentence
    else
      redirect_back fallback_location: calendar_path, alert: "Активной записи на это событие нет."
    end
  end

  private

  def set_event
    @event = Event.find(params[:id])
  end
end
