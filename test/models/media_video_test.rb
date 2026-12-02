require "test_helper"

class MediaVideoTest < ActiveSupport::TestCase
  def platform_of(url)
    video = MediaVideo.new(title: "Тест", video_url: url)
    video.validate
    video.platform
  end

  test "detects platform from url" do
    assert_equal "youtube", platform_of("https://www.youtube.com/watch?v=abc123456")
    assert_equal "youtube", platform_of("https://youtu.be/abc123456")
    assert_equal "vk", platform_of("https://vkvideo.ru/video-123_456")
    assert_equal "vk", platform_of("https://vk.com/video-123_456")
    assert_equal "rutube", platform_of("https://rutube.ru/video/abc123def456/")
    assert_equal "other", platform_of("https://example.com/video.mp4")
  end

  test "auto-generates youtube thumbnail" do
    video = MediaVideo.new(title: "Тест", video_url: "https://www.youtube.com/watch?v=dQw4w9WgXcQ")
    video.validate
    assert_equal "https://img.youtube.com/vi/dQw4w9WgXcQ/hqdefault.jpg", video.thumbnail_url
  end

  test "keeps explicit thumbnail untouched" do
    video = MediaVideo.new(title: "Тест", video_url: "https://www.youtube.com/watch?v=dQw4w9WgXcQ", thumbnail_url: "https://example.com/custom.jpg")
    video.validate
    assert_equal "https://example.com/custom.jpg", video.thumbnail_url
  end

  test "rejects unknown platform when url is blank" do
    video = MediaVideo.new(title: "Тест", video_url: nil, platform: "vimeo")
    assert_not video.valid?
  end

  test "rejects unknown category" do
    video = MediaVideo.new(title: "Тест", video_url: "https://example.com/v.mp4", category: "podcast")
    assert_not video.valid?
  end
end
