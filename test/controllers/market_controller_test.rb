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

  test "guest cannot open or submit the listing form" do
    get new_market_listing_path
    assert_redirected_to login_path

    assert_no_difference("MarketListing.count") do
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
    assert_redirected_to login_path
  end

  test "deal counts match the cards under the current filter" do
    MarketListing.create!(
      market_category: @category, deal_type: "sale", status: "sold",
      title: "Проданный лот фильтра", description: "Уже продан", price: 1,
      city: "Москва", contact_name: "Гонщик"
    )
    MarketListing.create!(
      market_category: @category, deal_type: "sale",
      title: "Лот в Сочи", description: "Другой город", price: 1,
      city: "Сочи", contact_name: "Гонщик"
    )

    get market_path(city: "Москва", deal_type: "sale")
    assert_response :success
    cards = css_select("h3").map(&:text).map(&:strip)
    assert_includes cards, "BMW M3 Track tool test"
    assert_includes cards, "Проданный лот фильтра"
    assert_not_includes cards, "Лот в Сочи"

    badge = Nokogiri::HTML(response.body).css("a").find { |link| link.text.include?("Продажа") }
    assert_equal cards.size, badge.at_css("span").text.to_i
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

  test "owner cannot attach someone else's garage car" do
    pilot = Pilot.create!(name: "Свой пилот маркета")
    other_pilot = Pilot.create!(name: "Чужой пилот маркета")
    @owner.update!(pilot: pilot)
    own_car = GarageCar.create!(pilot: pilot, make: "BMW", model: "M2", year: 2020, power_hp: 410)
    foreign_car = GarageCar.create!(pilot: other_pilot, make: "Audi", model: "RS3", year: 2021, power_hp: 400)

    login_as(@owner)
    assert_no_difference("MarketListing.count") do
      post market_path, params: {
        market_listing: {
          market_category_id: @category.id,
          deal_type: "sale",
          title: "Лот с чужим гаражом",
          description: "Не должен сохраниться с чужой машиной",
          price: 1000,
          city: "Москва",
          contact_name: @owner.name,
          garage_car_id: foreign_car.id
        }
      }
    end
    assert_response :unprocessable_entity

    post market_path, params: {
      market_listing: {
        market_category_id: @category.id,
        deal_type: "sale",
        title: "Лот со своим гаражом",
        description: "Своя машина даёт бейдж",
        price: 1000,
        city: "Москва",
        contact_name: @owner.name,
        garage_car_id: own_car.id
      }
    }
    listing = MarketListing.find_by!(title: "Лот со своим гаражом")
    assert_equal @owner.id, listing.user_id
    assert_equal own_car.id, listing.garage_car_id

    get market_path
    assert_includes response.body, "Гараж проверен"
    get market_listing_path(listing)
    assert_includes response.body, "Проверенная история из Гаража"
  end

  test "owner manages the listing from its page and can restore it" do
    login_as(@owner)
    get market_listing_path(@listing)
    assert_select "a[href=?]", edit_market_listing_path(@listing), text: "Редактировать"
    assert_select "form[action=?]", market_listing_status_path(@listing)

    patch market_listing_status_path(@listing), params: { status: "sold" }, headers: { "HTTP_REFERER" => market_listing_url(@listing) }
    assert_redirected_to market_listing_path(@listing)
    follow_redirect!
    assert_select "button", text: "Вернуть в каталог"

    get profile_url
    assert_select "button", text: "Вернуть в каталог"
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

  test "publishing form explains a missing category catalog" do
    MarketListing.delete_all
    MarketCategory.delete_all
    user = User.create!(name: "Продавец без категорий", email: "seller-empty-cat@example.com", password: "password123", role: "seller")
    post login_url, params: { email: user.email, password: "password123" }
    get new_market_listing_path
    assert_response :success
    assert_match "Категории каталога ещё не заведены", response.body
    assert_select "input[type=submit][value=?]", "Опубликовать объявление", count: 0
  end
end
