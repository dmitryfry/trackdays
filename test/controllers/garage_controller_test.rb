require "test_helper"

class GarageControllerTest < ActionDispatch::IntegrationTest
  setup do
    @pilot = Pilot.create!(name: "Михаил Алешин", pilot_class: "GT", car: "Porsche 911 GT3")
    @car = GarageCar.create!(
      pilot: @pilot,
      make: "Porsche",
      model: "911 GT3 RS",
      year: 2022,
      car_class: "GT",
      mass_kg: 1430,
      power_hp: 525,
      drivetrain: "RWD",
      specs: "- Suspension: KW Clubsport\n- Brakes: PFC",
      for_rent: true,
      car_of_the_week: true
    )
    @entry = @car.logbook_entries.create!(
      title: "Тестовый выезд на Moscow Raceway",
      content: "Прикатка новых колодок и проверка геометрии подвески.",
      date: Date.current,
      onboard_video_url: "https://www.youtube.com/watch?v=dQw4w9WgXcQ"
    )
  end

  test "should get index" do
    get garage_url
    assert_response :success
    assert_select "h1", text: /Гараж сообщества/
    assert_select "h2", text: /Porsche 911 GT3 RS/
  end

  test "should filter by rent" do
    get garage_url, params: { filter: "rent" }
    assert_response :success
    assert_select "h3", text: /Porsche 911 GT3 RS/
  end

  test "should get show" do
    get garage_car_url(@car)
    assert_response :success
    assert_select "h1", text: /Porsche 911 GT3 RS/
    assert_select "h4", text: /Тестовый выезд на Moscow Raceway/
  end

  test "should get feed" do
    get garage_feed_url
    assert_response :success
    assert_select "h1", text: /Лента обновлений бортжурналов/
    assert_select "h3", text: /Porsche 911 GT3 RS/
  end

  test "guest cannot open the new car form or write a logbook" do
    get new_garage_car_url
    assert_redirected_to login_url

    assert_no_difference("LogbookEntry.count") do
      post create_logbook_entry_url(@car), params: {
        logbook_entry: { title: "Чужая запись", content: "нельзя", date: Date.current }
      }
    end
    assert_redirected_to login_url
  end

  test "owner creates a car for their own pilot and ignores a foreign pilot id" do
    owner = User.create!(name: "Владелец Гаража", email: "garage-owner@example.com", password: "password123", role: "pilot")
    other = Pilot.create!(name: "Чужой пилот гаража")
    post login_url, params: { email: owner.email, password: "password123" }

    get new_garage_car_url
    assert_response :success
    assert_select "select[name='garage_car[pilot_id]']", count: 0

    assert_difference("GarageCar.count") do
      post garage_url, params: {
        garage_car: {
          pilot_id: other.id,
          make: "BMW",
          model: "M3 E92",
          year: 2011,
          car_class: "Touring",
          mass_kg: 1550,
          power_hp: 420,
          drivetrain: "RWD"
        }
      }
    end

    car = GarageCar.last
    assert_equal 3.69, car.weight_power_ratio
    assert_equal owner.reload.pilot_id, car.pilot_id
    assert_not_equal other.id, car.pilot_id
    assert_redirected_to garage_car_url(car)
  end

  test "only the owner or an admin can add a logbook entry" do
    owner = User.create!(name: "Хозяин машины", email: "car-owner@example.com", password: "password123", role: "pilot", pilot: @pilot)
    stranger = User.create!(name: "Чужой", email: "car-stranger@example.com", password: "password123", role: "pilot")
    admin = User.create!(name: "Админ гаража", email: "car-admin@example.com", password: "password123", role: "admin")

    post login_url, params: { email: stranger.email, password: "password123" }
    assert_no_difference("LogbookEntry.count") do
      post create_logbook_entry_url(@car), params: {
        logbook_entry: { title: "Чужая запись", content: "нет", date: Date.current }
      }
    end
    assert_redirected_to garage_car_url(@car)

    delete logout_url
    post login_url, params: { email: owner.email, password: "password123" }
    assert_difference("LogbookEntry.count") do
      post create_logbook_entry_url(@car), params: {
        logbook_entry: { title: "Замена масла и фильтров", content: "Motul", date: Date.current }
      }
    end

    delete logout_url
    post login_url, params: { email: admin.email, password: "password123" }
    assert_difference("LogbookEntry.count") do
      post create_logbook_entry_url(@car), params: {
        logbook_entry: { title: "Запись администратора", content: "ок", date: Date.current }
      }
    end
  end

  test "two cars of one pilot show their own dyno runs" do
    other = GarageCar.create!(pilot: @pilot, make: "Mazda", model: "MX-5", year: 2019, power_hp: 180)
    GpsDynoRun.create!(title: "Замер Porsche", car_model: "Porsche", car_mass_kg: 1430, calculated_hp: 525, calculated_torque_nm: 500, run_date: Date.current, pilot: @pilot, garage_car: @car)
    GpsDynoRun.create!(title: "Замер Mazda", car_model: "Mazda", car_mass_kg: 1100, calculated_hp: 180, calculated_torque_nm: 200, run_date: Date.current, pilot: @pilot, garage_car: other)

    get garage_car_url(@car)
    assert_includes response.body, "Замер Porsche"
    assert_not_includes response.body, "Замер Mazda"

    get garage_car_url(other)
    assert_includes response.body, "Замер Mazda"
    assert_not_includes response.body, "Замер Porsche"
  end

  test "car of the week shows an uploaded photo without a url" do
    @car.image.attach(io: File.open(Rails.root.join("test/fixtures/files/test_image.png")), filename: "cover.png", content_type: "image/png")
    @car.update!(image_url: nil)
    get garage_url
    assert_response :success
    assert_includes response.body, rails_blob_path(@car.image, only_path: true)
    assert_not_includes response.body, "images.unsplash.com"
  end
end
