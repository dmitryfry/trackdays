class EventRegistrationsController < ApplicationController
  before_action :require_user
  before_action :set_event

  def create
    registration = EventRegistration.find_by(user: current_user, event: @event)
    if registration&.active?
      redirect_to calendar_path, alert: "Вы уже записаны на это событие."
    elsif !@event.registration_open?
      redirect_to calendar_path, alert: "Запись закрыта: мест нет или событие уже прошло."
    else
      if registration
        registration.update!(status: "active")
      else
        EventRegistration.create!(user: current_user, event: @event)
      end
      EventMailer.track_day_registration(@event, current_user).deliver_later
      redirect_to calendar_path, notice: "Вы записаны на «#{@event.title}»!"
    end
  end

  def destroy
    registration = EventRegistration.find_by(user: current_user, event: @event, status: "active")
    if registration
      registration.update!(status: "cancelled")
      redirect_to calendar_path, notice: "Запись на «#{@event.title}» отменена."
    else
      redirect_to calendar_path, alert: "Активной записи на это событие нет."
    end
  end

  private

  def set_event
    @event = Event.find(params[:id])
  end
end
