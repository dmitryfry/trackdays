class SimBooking < ApplicationRecord
  STATUSES = %w[pending confirmed cancelled].freeze
  TIME_SLOTS = ["12:00 - 14:00", "14:00 - 16:00", "16:00 - 18:00", "18:00 - 20:00", "20:00 - 22:00"].freeze

  belongs_to :simulator_slot
  belongs_to :pilot, optional: true
  belongs_to :user, optional: true

  validates :customer_name, :customer_phone, :booking_date, :time_slot, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :time_slot, inclusion: { in: TIME_SLOTS, message: "недопустимый интервал" }, allow_nil: true
  validate :booking_date_not_in_past, on: :create
  validate :no_overlapping_booking, unless: :cancelled?

  before_validation :compute_total_price

  scope :active, -> { where(status: %w[pending confirmed]) }
  scope :upcoming, -> { active.where("booking_date >= ?", Date.current) }
  scope :pending, -> { where(status: "pending") }
  scope :confirmed, -> { where(status: "confirmed") }
  scope :cancelled, -> { where(status: "cancelled") }

  # Старт бронирования, разобранный из time_slot («12:00 - 14:00» → 12:00)
  def start_time
    match = time_slot.to_s.match(/(\d{1,2}):(\d{2})/)
    return nil unless match
    hour = match[1].to_i
    minute = match[2].to_i
    return nil if hour > 23 || minute > 59
    Time.zone.parse("#{booking_date} #{format('%02d:%02d', hour, minute)}") if booking_date.present?
  end

  def end_time
    return nil if start_time.nil?
    start_time + duration_hours.to_i.hours
  end

  def pending?
    status == "pending"
  end

  def confirmed?
    status == "confirmed"
  end

  def cancelled?
    status == "cancelled"
  end

  # Тот же полуинтервал [start, end), что и в проверке пересечений.
  def covers_window?(label)
    window = self.class.window_bounds(booking_date, label)
    return false if window.nil? || start_time.nil? || end_time.nil?

    window_start, window_end = window
    start_time < window_end && window_start < end_time
  end

  def occupied_interval_label
    return nil if start_time.nil? || end_time.nil?

    "#{start_time.strftime('%H:%M')}–#{end_time.strftime('%H:%M')}"
  end

  def self.window_bounds(date, label)
    return nil if date.blank?

    parts = label.to_s.scan(/(\d{1,2}):(\d{2})/)
    return nil unless parts.size == 2

    start_at = Time.zone.parse("#{date} #{format('%02d:%02d', parts[0][0].to_i, parts[0][1].to_i)}")
    end_at = Time.zone.parse("#{date} #{format('%02d:%02d', parts[1][0].to_i, parts[1][1].to_i)}")
    return nil if start_at.nil? || end_at.nil? || end_at <= start_at

    [start_at, end_at]
  end

  def belongs_to_user?(user)
    user_id == user.id
  end

  # Отмена пользователем возможна, пока сессия не началась
  def cancelable_by?(user)
    return false if user.nil? || cancelled?
    return false unless belongs_to_user?(user)
    return false if start_time.present? && start_time <= Time.current
    true
  end

  private

  def booking_date_not_in_past
    return if booking_date.blank?
    errors.add(:booking_date, "не может быть в прошлом") if booking_date < Date.current
  end

  # Пересечение интервалов: слот занят, пока есть другая активная бронь
  # с пересекающимся отрезком [start, end)
  def no_overlapping_booking
    return if simulator_slot_id.blank? || booking_date.blank? || start_time.blank? || end_time.blank?

    overlapping = SimBooking.active
                            .where(simulator_slot_id: simulator_slot_id, booking_date: booking_date)
    overlapping = overlapping.where.not(id: id) if persisted?

    interval_clash = overlapping.any? do |other|
      other_start = other.start_time
      other_end = other.end_time
      next false if other_start.nil? || other_end.nil?
      other_start < end_time && start_time < other_end
    end

    errors.add(:time_slot, "уже занят на эту дату и время") if interval_clash
  end

  def compute_total_price
    base = (simulator_slot&.hourly_rate_rub || 1500) * (duration_hours || 1)
    instructor_fee = with_instructor ? 1000 * (duration_hours || 1) : 0
    self.total_price_rub = base + instructor_fee
  end
end
