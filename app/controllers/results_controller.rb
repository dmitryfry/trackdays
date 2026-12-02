class ResultsController < ApplicationController
  def index
    @pilots = Pilot.joins(:lap_results).distinct.order(:name)
    @pilot = @pilots.find_by(id: params[:pilot_id]) || @pilots.first

    if @pilot
      @sessions = TimingSession.joins(:lap_results)
                               .where(lap_results: { pilot_id: @pilot.id })
                               .distinct
                               .order(started_at: :desc)

      if params.key?(:session_id)
        if params[:session_id].present?
          # запрошена конкретная сессия; несуществующий/чужой id — честное «нет результатов»
          @session = @sessions.find_by(id: params[:session_id])
          @lap_results = @session ? @pilot.lap_results.where(timing_session_id: @session.id).order(:lap_number, :session, :id) : LapResult.none
        else
          # «Все сессии пилота»
          @session = nil
          @lap_results = @pilot.lap_results.order(:lap_number, :session, :id)
        end
      else
        @session = @sessions.first
        @lap_results = @pilot.lap_results.where(timing_session_id: @session&.id).order(:lap_number, :session, :id)
      end
    else
      @sessions = TimingSession.none
      @session = nil
      @lap_results = LapResult.none
    end

    @best_lap = @lap_results.valid_laps.minimum(:lap_time)
    @best_sectors = {
      1 => @lap_results.minimum(:sector_1_time),
      2 => @lap_results.minimum(:sector_2_time),
      3 => @lap_results.minimum(:sector_3_time)
    }
  end
end
