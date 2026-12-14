class ResultsController < ApplicationController
  def index
    @pilots = Pilot.joins(:lap_results).distinct.order(:name)
    @pilot = @pilots.find_by(id: params[:pilot_id]) || @pilots.first

    if @pilot
      @sessions = TimingSession.joins(:lap_results)
                               .where(lap_results: { pilot_id: @pilot.id })
                               .distinct
                               .order(started_at: :desc)

      if params.key?(:session_id) && params[:session_id].blank?
        # «Все сессии пилота» — по времени сессии, затем по номеру круга
        @session = nil
        @lap_results = all_pilot_laps
      else
        requested = params[:session_id].presence
        @session = @sessions.find_by(id: requested) if requested
        # чужой session_id остаётся в форме после смены пилота — берём его сессию
        @session ||= @sessions.first
        @lap_results = @session ? @pilot.lap_results.where(timing_session_id: @session.id).order(:lap_number, :id) : LapResult.none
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

  private

  def all_pilot_laps
    @pilot.lap_results.left_joins(:timing_session).order(
      Arel.sql("timing_sessions.started_at ASC NULLS LAST, lap_results.lap_number ASC, lap_results.id ASC")
    )
  end
end
