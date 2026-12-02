require "test_helper"

class MarketControllerTest < ActionDispatch::IntegrationTest
  setup do
    @category = MarketCategory.create!(name: "Гоночные авто", slug: "race-cars-test")
    @listing = MarketListing.create!(
      market_category: @category,
      deal_type: "sale",
      title: "BMW M3 Track tool test",
      description: "Готовый корч под регламент",
      price: 3500000,
      city: "Москва",
      contact_name: "Гонщик",
      contact_phone: "+79991112233"
    )
  end

  test "should get market index" do
    get market_path
    assert_response :success
    assert_select "h1", /Гоночный Маркетплейс/
    assert_includes response.body, "BMW M3 Track tool test"
  end

  test "should filter listings by deal_type" do
    rent_listing = MarketListing.create!(
      market_category: @category,
      deal_type: "rent",
      title: "Аренда Radical SR3",
      description: "Аренда на трек-день",
      price: 150000,
      city: "Сочи",
      contact_name: "Сервис"
    )

    get market_path(deal_type: "rent")
    assert_response :success
    assert_includes response.body, "Аренда Radical SR3"
    assert_not_includes response.body, "BMW M3 Track tool test"
  end

  test "should show listing details" do
    get market_listing_path(@listing)
    assert_response :success
    assert_includes response.body, "BMW M3 Track tool test"
    assert_includes response.body, "Контакты продавца"
  end

  test "should get new listing form" do
    get new_market_listing_path
    assert_response :success
    assert_select "form"
  end

  test "should create market listing" do
    assert_difference("MarketListing.count", 1) do
      post market_path, params: {
        market_listing: {
          market_category_id: @category.id,
          deal_type: "sale",
          title: "Porsche Cayman GT4 Clubsport",
          description: "Пробег 5000 км, без ДТП, готов к гонкам",
          price: 14000000,
          city: "Санкт-Петербург",
          contact_name: "Алексей",
          contact_phone: "+79001234567"
        }
      }
    end

    new_listing = MarketListing.last
    assert_redirected_to market_listing_path(new_listing)
    follow_redirect!
    assert_includes response.body, "Porsche Cayman GT4 Clubsport"
  end
end

class MarketManagementTest < ActionDispatch::IntegrationTest
  setup do
    @category = MarketCategory.create!(name: "Управляемые лоты", slug: "managed-lots-test")
    @owner = User.create!(name: "Владелец Лота", email: "lot-owner@example.com", password: "password123", role: "pilot")
    @other = User.create!(name: "Посторонний", email: "lot-other@example.com", password: "password123", role: "pilot")
    @admin = User.create!(name: "Админ Лотов", email: "lot-admin@example.com", password: "password123", role: "admin")
    @listing = MarketListing.create!(
      market_category: @category,
      user: @owner,
      deal_type: "sale",
      title: "Продаваемая Subaru WRX STI",
      description: "Полная подготовка, слики в комплекте",
      price: 1250000,
      city: "Москва",
      contact_name: "Владелец Лота",
      contact_phone: "+79995554433"
    )
  end

  def login_as(user)
    post login_url, params: { email: user.email, password: "password123" }
  end

  test "owner can edit and update own listing" do
    login_as(@owner)
    get edit_market_listing_path(@listing)
    assert_response :success

    patch market_listing_update_path(@listing), params: {
      market_listing: { title: "Обновлённая Subaru WRX STI", price: 1190000 }
    }
    assert_redirected_to market_listing_path(@listing)
    @listing.reload
    assert_equal "Обновлённая Subaru WRX STI", @listing.title
    assert_equal 1190000, @listing.price
  end

  test "owner marks listing sold and it stays visible with badge" do
    login_as(@owner)
    patch market_listing_status_path(@listing), params: { status: "sold" }
    assert_redirected_to market_path
    @listing.reload
    assert_equal "sold", @listing.status

    get market_path
    assert_response :success
    assert_includes response.body, "Продаваемая Subaru WRX STI"
    assert_includes response.body, "Продано"
  end

  test "owner withdraws and returns listing" do
    login_as(@owner)
    patch market_listing_status_path(@listing), params: { status: "paused" }
    @listing.reload
    assert_equal "paused", @listing.status

    patch market_listing_status_path(@listing), params: { status: "active" }
    @listing.reload
    assert_equal "active", @listing.status
  end

  test "foreign user cannot manage listing" do
    login_as(@other)

    get edit_market_listing_path(@listing)
    assert_redirected_to market_path

    patch market_listing_update_path(@listing), params: {
      market_listing: { title: "Взломано" }
    }
    assert_redirected_to market_path
    @listing.reload
    assert_equal "Продаваемая Subaru WRX STI", @listing.title

    patch market_listing_status_path(@listing), params: { status: "sold" }
    @listing.reload
    assert_equal "active", @listing.status

    delete market_listing_destroy_path(@listing)
    assert_redirected_to market_path
    assert MarketListing.exists?(@listing.id)
  end

  test "guest cannot manage listing" do
    get edit_market_listing_path(@listing)
    assert_redirected_to market_path

    patch market_listing_update_path(@listing), params: {
      market_listing: { title: "Гостевая правка" }
    }
    assert_redirected_to market_path
    @listing.reload
    assert_equal "Продаваемая Subaru WRX STI", @listing.title
  end

  test "admin can manage any listing" do
    login_as(@admin)
    patch market_listing_status_path(@listing), params: { status: "sold" }
    @listing.reload
    assert_equal "sold", @listing.status

    delete market_listing_destroy_path(@listing)
    assert_redirected_to market_path
    assert_not MarketListing.exists?(@listing.id)
  end

  test "profile shows my listings block with statuses" do
    login_as(@owner)
    @listing.update!(status: "sold")
    get profile_url
    assert_response :success
    assert_select "h2", text: /Мои объявления/
    assert_includes response.body, "Продаваемая Subaru WRX STI"
    assert_includes response.body, "Продано"
  end

  test "created listing links to logged-in user" do
    login_as(@owner)
    post market_path, params: {
      market_listing: {
        market_category_id: @category.id,
        deal_type: "rent",
        title: "Аренда моего рига",
        description: "Полный боевой комплект",
        price: 40000,
        city: "Игора Драйв",
        contact_name: @owner.name
      }
    }
    listing = MarketListing.find_by(title: "Аренда моего рига")
    assert_not_nil listing
    assert_equal @owner.id, listing.user_id
  end
end

class MarketImageUploadTest < ActionDispatch::IntegrationTest
  setup do
    @category = MarketCategory.create!(name: "Лоты с фото", slug: "photo-lots-test")
    @owner = User.create!(name: "Загрузчик Лотов", email: "lot-upload@example.com", password: "password123", role: "pilot")
  end

  test "user uploads photo when creating listing" do
    post login_url, params: { email: @owner.email, password: "password123" }
    post market_path, params: {
      market_listing: {
        market_category_id: @category.id,
        deal_type: "sale",
        title: "Лот с загруженным фото",
        description: "Фото прикреплено файлом",
        city: "Москва",
        contact_name: "Загрузчик Лотов",
        image: fixture_file_upload("test_image.png", "image/png")
      }
    }
    assert_redirected_to market_listing_path(MarketListing.last)

    listing = MarketListing.find_by(title: "Лот с загруженным фото")
    assert listing.image.attached?
    assert_equal "image/png", listing.image.blob.content_type
  end

  test "listing with invalid image file is rejected" do
    post login_url, params: { email: @owner.email, password: "password123" }
    post market_path, params: {
      market_listing: {
        market_category_id: @category.id,
        deal_type: "sale",
        title: "Лот с битым файлом",
        description: "Текст вместо изображения",
        city: "Москва",
        contact_name: "Загрузчик Лотов",
        image: fixture_file_upload("not_an_image.txt", "text/plain")
      }
    }
    assert_response :unprocessable_entity
    assert_nil MarketListing.find_by(title: "Лот с битым файлом")
  end
end
