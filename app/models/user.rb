class User < ApplicationRecord
  ROLES = %w[admin pilot track_owner organizer seller spectator].freeze

  has_secure_password

  belongs_to :pilot, optional: true
  has_many :articles, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :event_registrations, dependent: :destroy
  has_many :sim_bookings, dependent: :destroy
  has_many :market_listings, dependent: :nullify

  has_one_attached :avatar
  validate :validate_avatar_attachment

  validates :name, presence: true
  validates :email, presence: true, uniqueness: { case_sensitive: false }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :role, inclusion: { in: ROLES }

  before_validation :normalize_email

  RESET_TOKEN_TTL = 30.minutes

  def ensure_pilot!
    return pilot if pilot
    created = Pilot.create!(name: name.presence || email)
    update!(pilot: created)
    created
  end

  def role_title
    case role
    when "admin" then "Администратор"
    when "pilot" then "Пилот"
    when "track_owner" then "Владелец автодрома"
    when "organizer" then "Организатор"
    when "seller" then "Продавец"
    else "Зритель / Участник"
    end
  end

  # Выдаёт одноразовый токен восстановления: в БД хранится SHA2-дайджест
  def generate_reset_token!
    raw_token = SecureRandom.urlsafe_base64(24)
    update!(reset_digest: Digest::SHA2.hexdigest(raw_token), reset_sent_at: Time.current)
    raw_token
  end

  def reset_token_valid?(raw_token)
    return false if reset_digest.blank? || reset_sent_at.blank? || raw_token.blank?
    ActiveSupport::SecurityUtils.secure_compare(reset_digest, Digest::SHA2.hexdigest(raw_token)) &&
      reset_sent_at > RESET_TOKEN_TTL.ago
  end

  def clear_reset_token!
    update!(reset_digest: nil, reset_sent_at: nil)
  end

  # Объявления кабинета: прямая связь user и лоты, привязанные к пилоту пользователя.
  def owned_market_listings
    relation = MarketListing.where(user_id: id)
    relation = relation.or(MarketListing.where(pilot_id: pilot_id)) if pilot_id.present?
    relation.order(created_at: :desc)
  end

  def avatar_src
    if avatar.attached?
      Rails.application.routes.url_helpers.rails_blob_path(avatar, only_path: true)
    else
      avatar_url.presence
    end
  end

  private

  def validate_avatar_attachment
    blob = avatar.attachment&.blob
    return if blob.nil?
    unless ImageAttachable::ALLOWED_IMAGE_TYPES.include?(blob.content_type)
      errors.add(:avatar, "допустимы только JPEG, PNG, WebP или GIF")
    end
    if blob.byte_size > ImageAttachable::MAX_IMAGE_SIZE
      errors.add(:avatar, "не должен превышать 5 МБ")
    end
  end

  def normalize_email
    self.email = email.to_s.strip.downcase
  end
end
