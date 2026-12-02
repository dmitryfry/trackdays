class CalendarController < ApplicationController
  def index
    @events = Event.includes(:track).scheduled.order(:date)
    @tracks = Track.order(:name)
    @my_registrations = current_user ? current_user.event_registrations.active.includes(event: :track).index_by(&:event_id) : {}
  end
end
