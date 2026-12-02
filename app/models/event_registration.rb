class EventRegistration < ApplicationRecord
  belongs_to :user
  belongs_to :event

  validates :status, inclusion: { in: %w[active cancelled] }
  # Одна запись на пользователя и событие: контроллер переключает статус,
  # повторная запись после отмены возвращает запись в active
  validates :event_id, uniqueness: { scope: :user_id }

  scope :active, -> { where(status: "active") }
  scope :cancelled, -> { where(status: "cancelled") }

  def active?
    status == "active"
  end
end
