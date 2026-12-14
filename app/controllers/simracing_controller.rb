class SimracingController < ApplicationController
  def servers
    @servers = SimServer.order(
      Arel.sql("CASE status WHEN 'online' THEN 0 WHEN 'maintenance' THEN 1 ELSE 2 END"),
      online_drivers: :desc
    )
    @tracks = Track.all
  end

  def leaderboard
    scope = SimLapRecord.includes(:pilot, :track)
    scope = scope.where(track_id: params[:track_id]) if params[:track_id].present?
    scope = scope.where("car_name ILIKE ?", "%#{params[:car]}%") if params[:car].present?
    ordered = scope.order(:lap_time).to_a
    @leaderboard_groups = ordered.group_by(&:track).sort_by { |track, _records| track&.name.to_s }
    @tracks = Track.order(:name)
  end

  def mods
    @mods = SimMod.order(created_at: :desc)
    @mods = @mods.where(mod_type: params[:type]) if params[:type].present?
  end
end
