class WikiConversation < ApplicationRecord
  belongs_to :user, optional: true

  validates :question, presence: true
  validates :answer, presence: true

  # Лимит AI-запросов: не больше 10 вопросов за 10 минут с одного источника
  MAX_QUESTIONS_PER_WINDOW = 10
  RATE_WINDOW = 10.minutes

  def self.rate_limited?(user:, ip:)
    scope = user.present? ? where(user_id: user.id) : where(ip_address: ip)
    scope.where("created_at > ?", RATE_WINDOW.ago).count >= MAX_QUESTIONS_PER_WINDOW
  end
end
