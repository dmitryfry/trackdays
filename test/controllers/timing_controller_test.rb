require "test_helper"

class TimingControllerTest < ActionDispatch::IntegrationTest
  setup do
    @track = Track.create!(name: "Test Ring", length_km: 3.5, turns: 12)
    @timing_session = TimingSession.create!(
      track: @track,
      name: "Track Day Session 1",
      session_type: "track_day",
      status: "live",
      started_at: Time.current
    )
    @pilot = Pilot.create!(name: "Иван Тестов", car: "BMW M3")
    @lap = LapResult.create!(
      timing_session: @timing_session,
      pilot: @pilot,
      lap_number: 1,
      lap_time: 98.420,
      sector_1_time: 28.5,
      sector_2_time: 37.2,
      sector_3_time: 32.72,
      top_speed: 220.5,
      is_valid: true
    )
  end

  test "should get index" do
    get timing_url
    assert_response :success
    assert_select "h1", text: /Live Timing/i
  end

  test "should show timing session" do
    get timing_session_url(@timing_session)
    assert_response :success
    assert_includes response.body, "Track Day Session 1"
    assert_includes response.body, "Иван Тестов"
  end

  test "should get live feed json" do
    get "/timing/#{@timing_session.id}/live_feed"
    assert_response :success
    json = JSON.parse(response.body)
    assert_equal @timing_session.id, json["session_id"]
    assert_equal 1, json["results"].length
    assert_equal "Иван Тестов", json["results"].first["pilot_name"]
  end

  test "index shows live badge only when live sessions exist" do
    get timing_url
    assert_response :success
    assert_select "span", text: /В эфире: 1/

    @timing_session.update!(status: "finished")
    get timing_url
    assert_response :success
    assert_select "span", text: /В эфире/, count: 0
  end

  test "live session page includes polling client" do
    get timing_session_url(@timing_session)
    assert_response :success
    assert_select "#live-board"
    assert response.body.include?("live_feed"), "JS-клиент должен опрашивать live_feed"
    assert response.body.include?("setInterval(poll, 6000)")
  end

  test "stale live session drops the on-air badge" do
    @lap.update_columns(created_at: 20.minutes.ago)
    @timing_session.update_columns(started_at: 30.minutes.ago)

    get timing_url
    assert_response :success
    assert_equal "finished", @timing_session.reload.status
    assert_select "span", text: /В эфире/, count: 0
    assert_not_includes response.body, "+22°C"
    assert_not_includes response.body, "Сухо"
  end

  test "blank weather stays blank" do
    get timing_session_url(@timing_session)
    assert_response :success
    assert_not_includes response.body, "+22°C"
    assert_not_includes response.body, "+28°C"
    assert_not_includes response.body, "+29°C"
    assert_not_includes response.body, "Сухо"
  end

  test "green sector legend matches cells that are not the session best" do
    other = Pilot.create!(name: "Второй Пилот", car: "Audi RS3")
    LapResult.create!(
      timing_session: @timing_session,
      pilot: other,
      lap_number: 1,
      lap_time: 110.0,
      sector_1_time: 40.0,
      sector_2_time: 40.0,
      sector_3_time: 30.0,
      is_valid: true
    )

    get timing_session_url(@timing_session)
    assert_response :success
    assert_includes response.body, "Зеленый: не лучший сектор сессии"
    assert_select "td.text-purple-600", minimum: 1
    assert_select "td.text-emerald-600", minimum: 1
  end

  test "admin can finish a live session" do
    admin = User.create!(name: "Админ тайминга", email: "timing-admin@example.com", password: "password123", role: "admin")
    post login_url, params: { email: admin.email, password: "password123" }

    get timing_session_url(@timing_session)
    assert_select "form[action=?]", admin_timing_finish_path(@timing_session)

    patch admin_timing_finish_path(@timing_session)
    assert_redirected_to timing_session_path(@timing_session)
    assert_equal "finished", @timing_session.reload.status
  end

  test "finished session page has no polling client or live indicator" do
    @timing_session.update!(status: "finished")
    get timing_session_url(@timing_session)
    assert_response :success
    assert_not response.body.include?("setInterval(poll"), "не-live сессия не должна опрашивать фид"
    assert_not response.body.include?("Автообновление активно")
    assert_select "#live-status", count: 0
  end
end
