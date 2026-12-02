class Event < ApplicationRecord
  belongs_to :track
  has_many :lap_results, dependent: :destroy
  has_many :event_registrations, dependent: :destroy
  has_many :registered_users, through: :event_registrations, source: :user

  KINDS = %w[track_day sport other].freeze
  STATUSES = %w[scheduled cancelled completed].freeze

  validates :kind, inclusion: { in: KINDS }
  validates :status, inclusion: { in: STATUSES }
  validates :external_id, uniqueness: { scope: :source }, allow_nil: true

  scope :scheduled, -> { where(status: "scheduled") }
  scope :upcoming, -> { scheduled.where("date >= ?", Date.current).order(:date) }
  scope :imported, -> { where.not(source: nil) }
  scope :manual, -> { where(source: nil) }

  # Занятые слоты = внешние (из синка/админки) + внутренние записи пользователей.
  # slots_booked остаётся зоной ответственности внешнего синка.
  def occupied_slots
    slots_booked.to_i + event_registrations.active.count
  end

  def available_slots
    return nil if slots_total.blank?
    [(slots_total - occupied_slots), 0].max
  end

  def slots_available?
    slots_total.blank? || available_slots.to_i.positive?
  end

  def registration_open?
    (date.blank? || date >= Date.current) && slots_available?
  end

  def track_day?
    kind == "track_day"
  end

  def kind_label
    case kind
    when "track_day" then "Track Day"
    when "sport" then "Спорт"
    else "Другое"
    end
  end
end

