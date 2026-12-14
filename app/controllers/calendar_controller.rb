class CalendarController < ApplicationController
  def index
    @tracks = Track.order(:name)
    @track = @tracks.find_by(id: params[:track_id]) if params[:track_id].present?
    @events = Event.includes(:track).scheduled.order(:date)
    @events = @events.where(track_id: @track.id) if @track
    @my_registrations = current_user ? current_user.event_registrations.active.includes(event: :track).index_by(&:event_id) : {}
  end
end
