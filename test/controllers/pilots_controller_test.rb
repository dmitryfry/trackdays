require "test_helper"

class PilotsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @team = Team.create!(name: "Test Team", slug: "test-team")
    @pilot = Pilot.create!(
      name: "Петр Скоростной",
      car: "Lada Vesta TCR",
      team: @team,
      pilot_class: "TCR",
      points: 80
    )
  end

  test "should get index" do
    get pilots_url
    assert_response :success
    assert_includes response.body, "Петр Скоростной"
  end

  test "should show pilot" do
    get pilot_url(@pilot)
    assert_response :success
    assert_includes response.body, "Петр Скоростной"
    assert_includes response.body, "Lada Vesta TCR"
    assert_includes response.body, "Test Team"
  end

  test "empty profile does not invent a lap, city, or number" do
    get pilot_url(@pilot)
    assert_response :success
    assert_not_includes response.body, "1:52.410"
    assert_not_includes response.body, "Москва"
    assert_not_includes response.body, "#99"
    assert_includes response.body, "Подтверждённых кругов пока нет"
  end

  test "own best lap and number stay on the profile" do
    @pilot.update!(best_lap: "1:40.200", racing_number: 7, hometown: "Казань")
    get pilot_url(@pilot)
    assert_response :success
    assert_includes response.body, "1:40.200"
    assert_includes response.body, "#7"
    assert_includes response.body, "Казань"
  end
end
