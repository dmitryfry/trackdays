class TimingSession < ApplicationRecord
  belongs_to :track
  belongs_to :event, optional: true
  has_many :lap_results, dependent: :destroy

  validates :name, presence: true
  validates :status, inclusion: { in: %w[live finished scheduled] }

  scope :live_now, -> { where(status: "live").order(started_at: :desc) }
  scope :recent, -> { order(created_at: :desc) }

  STALE_AFTER = 15.minutes

  def live?
    status == "live"
  end

  def self.finish_stale!(now: Time.current)
    live_now.find_each do |session|
      last_activity = session.lap_results.maximum(:created_at) || session.started_at || session.created_at
      next if last_activity.present? && last_activity >= now - STALE_AFTER

      session.update!(status: "finished")
    end
  end
end
