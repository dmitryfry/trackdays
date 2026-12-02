# Валидация одного прикреплённого изображения: тип и размер.
# Подключается к моделям с attachment :image; имя URL-поля для фолбэка
# настраивается через self.image_fallback_attribute.
module ImageAttachable
  extend ActiveSupport::Concern

  ALLOWED_IMAGE_TYPES = %w[image/jpeg image/png image/webp image/gif].freeze
  MAX_IMAGE_SIZE = 5.megabytes

  included do
    has_one_attached :image
    class_attribute :image_fallback_attribute, default: :image_url
    validate :validate_image_attachment
  end

  # Ссылка на картинку для отображения: вложение имеет приоритет, иначе — URL-поле
  def image_src
    if image.attached?
      Rails.application.routes.url_helpers.rails_blob_path(image, only_path: true)
    else
      public_send(self.class.image_fallback_attribute).presence
    end
  end

  private

  def validate_image_attachment
    blob = image.attachment&.blob
    return if blob.nil?
    unless ImageAttachable::ALLOWED_IMAGE_TYPES.include?(blob.content_type)
      errors.add(:image, "допустимы только JPEG, PNG, WebP или GIF")
    end
    if blob.byte_size > ImageAttachable::MAX_IMAGE_SIZE
      errors.add(:image, "не должен превышать 5 МБ")
    end
  end
end
