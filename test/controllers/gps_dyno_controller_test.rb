require "test_helper"

class GpsDynoControllerTest < ActionDispatch::IntegrationTest
  setup do
    @pilot = Pilot.create!(name: "Диновый Пилот", car: "BMW M3", pilot_class: "Time Attack")
    @user = User.create!(name: "Диновый Юзер", email: "dyno-user@example.com", password: "password123", role: "pilot", pilot: @pilot)
    @car = GarageCar.create!(pilot: @pilot, make: "BMW", model: "M3 E92", year: 2011, mass_kg: 1600.0, power_hp: 420)
    @foreign_car = GarageCar.create!(make: "Audi", model: "RS3", year: 2021, mass_kg: 1500.0, power_hp: 400)
    @dyno = GpsDynoRun.create!(
      title: "Test Dyno Car",
      car_model: "Porsche 911",
      car_mass_kg: 1450,
      calculated_hp: 450,
      calculated_torque_nm: 500,
      run_date: Date.current
    )
    @demo_run = GpsDynoRun.create!(
      title: "Demo Simulated Pull",
      car_model: "Demo Car",
      car_mass_kg: 1450,
      calculated_hp: 300,
      calculated_torque_nm: 350,
      run_date: Date.current,
      is_demo: true
    )
  end

  def login_as(user)
    post login_url, params: { email: user.email, password: "password123" }
  end

  test "should get index" do
    get power_url
    assert_response :success
    assert_includes response.body, "Test Dyno Car"
    # демо-замеры не смешиваются с реальным топом
    assert_not response.body.include?("Demo Simulated Pull")
  end

  test "demo runs are shown under the demo filter with badge" do
    get power_url, params: { demo: 1 }
    assert_response :success
    assert_includes response.body, "Demo Simulated Pull"
    assert_includes response.body, "ДЕМО"
    assert_not response.body.include?("Test Dyno Car")
  end

  test "new form requires login" do
    get new_gps_dyno_url
    assert_redirected_to login_url
  end

  test "create requires login" do
    assert_no_difference("GpsDynoRun.count") do
      post "/power", params: { title: "Гостевой замер", car_model: "VW", car_mass_kg: 1500 }
    end
    assert_redirected_to login_url
  end

  test "logged-in user creates real run linked to own pilot and car" do
    login_as(@user)
    log_file = fixture_file_upload("gps_dyno_log.csv", "text/csv")
    assert_difference("GpsDynoRun.count") do
      post "/power", params: {
        title: "M3 с логом Dragy",
        car_model: "BMW M3 E92",
        car_mass_kg: 1600,
        garage_car_id: @car.id,
        log_file: log_file
      }
    end
    run = GpsDynoRun.last
    assert_redirected_to gps_dyno_run_path(run)
    assert_equal @pilot.id, run.pilot_id
    assert_equal @car.id, run.garage_car_id
    assert_not run.demo?, "замер с файлом не должен быть демо"
    follow_redirect!
    assert_includes response.body, "M3 с логом Dragy"
    assert_includes response.body, "Машина из гаража"
  end

  test "run without file is marked as demo" do
    login_as(@user)
    post "/power", params: { title: "Симулированный прогон", car_model: "VW Golf R", car_mass_kg: 1550 }
    run = GpsDynoRun.last
    assert run.demo?
    follow_redirect!
    assert_includes response.body, "ДЕМО"
  end

  test "foreign garage car is not linked" do
    login_as(@user)
    post "/power", params: {
      title: "Попытка чужой машины",
      car_model: "Audi RS3",
      car_mass_kg: 1500,
      garage_car_id: @foreign_car.id
    }
    run = GpsDynoRun.last
    assert_nil run.garage_car_id
  end

  test "should show dyno run with svg curve" do
    get gps_dyno_run_url(@dyno)
    assert_response :success
    assert_includes response.body, "Test Dyno Car"
    assert_includes response.body, "450"
  end
end
