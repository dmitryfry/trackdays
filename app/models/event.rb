class Event < ApplicationRecord
  belongs_to :track
  has_many :lap_results, dependent: :destroy
  has_many :event_registrations, dependent: :destroy
  has_many :registered_users, through: :event_registrations, source: :user
  has_many :timing_sessions, dependent: :nullify
  has_many :logbook_entries, dependent: :nullify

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

  def past?
    date.present? && date < Date.current
  end

  def registration_open?
    !past? && slots_available?
  end

  # Одна запись на последний слот: строка события блокируется, повторная проверка
  # видит уже созданную регистрацию. Возвращает :registered, :already или :closed.
  def register!(user)
    with_lock do
      registration = event_registrations.find_by(user_id: user.id)
      if registration&.active?
        :already
      elsif !registration_open?
        :closed
      else
        if registration
          registration.update!(status: "active")
        else
          event_registrations.create!(user: user)
        end
        :registered
      end
    end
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

