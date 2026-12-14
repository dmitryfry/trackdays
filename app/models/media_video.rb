class MediaVideo < ApplicationRecord
  PLATFORMS = %w[youtube vk rutube other].freeze
  CATEGORIES = %w[onboard broadcast tutorial].freeze

  belongs_to :track, optional: true
  belongs_to :pilot, optional: true

  validates :title, :video_url, presence: true
  validates :platform, inclusion: { in: PLATFORMS }
  validates :category, inclusion: { in: CATEGORIES }

  before_validation :detect_platform, :auto_thumbnail

  scope :onboard_clips, -> { where(category: 'onboard') }
  scope :live_broadcasts, -> { where(category: 'broadcast') }
  scope :tutorials, -> { where(category: 'tutorial') }

  def category_label
    {
      "onboard" => "Бортовая",
      "broadcast" => "Трансляция",
      "tutorial" => "Урок"
    }.fetch(category, category)
  end

  private

  # Авто-детект платформы по URL (YouTube / VK / Rutube), как в LogbookEntry
  def detect_platform
    return if video_url.blank?

    self.platform = if video_url.include?("youtube.com") || video_url.include?("youtu.be")
                      "youtube"
                    elsif video_url.include?("vk.com") || video_url.include?("vkvideo.ru")
                      "vk"
                    elsif video_url.include?("rutube.ru")
                      "rutube"
                    else
                      "other"
                    end
  end

  # Для YouTube превью можно вывести из ID ролика
  def auto_thumbnail
    return if thumbnail_url.present?
    return unless platform == "youtube" && video_url.present?

    match = video_url.match(/(?:v=|youtu\.be\/|embed\/|shorts\/)([\w-]{6,})/)
    self.thumbnail_url = "https://img.youtube.com/vi/#{match[1]}/hqdefault.jpg" if match
  end
end
