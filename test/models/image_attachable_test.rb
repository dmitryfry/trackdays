require "zlib"
require "test_helper"

class ImageAttachableTest < ActiveSupport::TestCase
  setup do
    @user = User.create!(name: "Файловый Тестер", email: "file-test@example.com", password: "password123", role: "pilot")
    @category = MarketCategory.create!(name: "Файловые лоты", slug: "file-lots-test")
  end

  def valid_image
    Rack::Test::UploadedFile.new(Rails.root.join("test/fixtures/files/test_image.png"), "image/png")
  end

  def not_an_image
    Rack::Test::UploadedFile.new(Rails.root.join("test/fixtures/files/not_an_image.txt"), "text/plain")
  end

  test "attached image takes priority over url field in image_src" do
    listing = MarketListing.create!(
      market_category: @category,
      user: @user,
      title: "Лот с файлом",
      description: "Тест вложения",
      city: "Москва",
      contact_name: "Тестер",
      image_url: "https://example.com/url.jpg",
      image: valid_image
    )
    assert listing.image.attached?
    assert listing.image_src.start_with?("/rails/active_storage/blobs/")
  end

  test "image_src falls back to url field" do
    listing = MarketListing.create!(
      market_category: @category,
      user: @user,
      title: "Лот с URL",
      description: "Без вложения",
      city: "Москва",
      contact_name: "Тестер",
      image_url: "https://example.com/url.jpg"
    )
    assert_not listing.image.attached?
    assert_equal "https://example.com/url.jpg", listing.image_src
  end

  test "non-image file is rejected" do
    listing = MarketListing.new(
      market_category: @category,
      user: @user,
      title: "Лот с мусором",
      description: "Текст вместо фото",
      city: "Москва",
      contact_name: "Тестер",
      image: not_an_image
    )
    assert_not listing.valid?
    assert listing.errors[:image].any?
  end

  test "oversized image is rejected" do
    big_path = Rails.root.join("tmp", "big_image.png")
    File.open(big_path, "wb") { |f| f.write(Zlib::Deflate.deflate("x" * (6 * 1024 * 1024))) } # ~6MB
    upload = Rack::Test::UploadedFile.new(big_path, "image/png")
    listing = MarketListing.new(
      market_category: @category,
      user: @user,
      title: "Лот с гигантом",
      description: "Слишком большой файл",
      city: "Москва",
      contact_name: "Тестер",
      image: upload
    )
    assert_not listing.valid?
    assert listing.errors[:image].any?
  ensure
    File.delete(big_path) if big_path && File.exist?(big_path)
  end

  test "article attachment falls back to cover_image_url" do
    article = Article.create!(
      user: @user,
      title: "Статья с обложкой-файлом",
      category: "guide",
      content: "Текст",
      image: valid_image
    )
    assert article.image.attached?
    assert article.image_src.start_with?("/rails/active_storage/blobs/")

    article_url = Article.create!(
      user: @user,
      title: "Статья с URL-обложкой",
      category: "guide",
      content: "Текст",
      cover_image_url: "https://example.com/cover.jpg"
    )
    assert_equal "https://example.com/cover.jpg", article_url.image_src
  end

  test "user avatar upload works and invalid type rejected" do
    @user.update!(avatar: valid_image)
    assert @user.avatar_src.start_with?("/rails/active_storage/blobs/")

    @user.avatar.purge
    assert_raises(ActiveRecord::RecordInvalid) do
      @user.update!(avatar: not_an_image)
    end
  end
end
