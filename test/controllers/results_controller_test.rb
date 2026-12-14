require "test_helper"

class ResultsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @track = tracks(:one)
    @pilot = Pilot.create!(name: "Пилот С Кругами", car: "Subaru WRX STI", pilot_class: "Time Attack")
    @other_pilot = Pilot.create!(name: "Пилот Без Кругов", car: "Mazda MX-5", pilot_class: "Любитель")

    @session = TimingSession.create!(
      track: @track,
      name: "Тестовая сессия тайминга",
      session_type: "track_day",
      started_at: Time.current,
      status: "finished"
    )

    @valid_lap = LapResult.create!(
      pilot: @pilot,
      timing_session: @session,
      lap_number: 1,
      session: 1,
      lap_time: 100.5,
      is_valid: true,
      sector_1_time: 30.0,
      sector_2_time: 35.0,
      sector_3_time: 35.5,
      top_speed: 230.4
    )
    @slow_valid_lap = LapResult.create!(
      pilot: @pilot,
      timing_session: @session,
      lap_number: 2,
      session: 1,
      lap_time: 103.2,
      is_valid: true,
      sector_1_time: 31.5,
      sector_2_time: 36.0,
      sector_3_time: 35.7,
      top_speed: 226.0
    )
    @invalid_lap = LapResult.create!(
      pilot: @pilot,
      timing_session: @session,
      lap_number: 3,
      session: 1,
      lap_time: 99.9,
      is_valid: false,
      sector_1_time: 29.8
    )
    @empty_session = TimingSession.create!(
      track: @track,
      name: "Сессия без кругов",
      session_type: "track_day",
      started_at: Time.current,
      status: "finished"
    )
  end

  test "should get index with real data for selected pilot and session" do
    get results_url, params: { pilot_id: @pilot.id, session_id: @session.id }
    assert_response :success
    assert_select "h1", text: /Результаты соревнований/
    assert_select "p", text: /Пилот С Кругами/
    assert_select "td", text: /1:40.500/
    assert_select "span", text: "Valid", minimum: 2
    assert_select "span", text: "Invalid", minimum: 1
    assert_select "path[stroke='#22c55e']", count: 1 # линия прогресса валидных кругов
  end

  test "selects pilot and session via params" do
    get results_url, params: { pilot_id: @pilot.id, session_id: @session.id }
    assert_response :success
    assert_select "p", text: /Пилот С Кругами/
    assert_select "option[selected=selected]", text: /Тестовая сессия тайминга/

    # пилот без кругов не входит в селектор — выборка откатывается на дефолт
    # (первый по алфавиту пилот с кругами — фикстурный MyString)
    get results_url, params: { pilot_id: @other_pilot.id }
    assert_response :success
    assert_select "p", text: /Пилот: MyString/

    # чужая сессия не обнуляет круги выбранного пилота
    get results_url, params: { pilot_id: @pilot.id, session_id: @empty_session.id }
    assert_response :success
    assert_select "p", text: /Тестовая сессия тайминга/
    assert_select "td", text: /1:40.500/
  end

  test "shows honest empty state when no pilot has laps" do
    LapResult.destroy_all
    get results_url
    assert_response :success
    assert_select "p", text: /Нет результатов/
    assert_not response.body.include?("Пилот С Кругами")
  end

  test "highlights best valid lap and best sectors" do
    get results_url, params: { pilot_id: @pilot.id, session_id: @session.id }
    assert_response :success
    assert_select "span", text: "★", count: 1 # лучший валидный круг 100.5
    assert_select "td.text-yellow-400", count: 3 # по одному лучшему сектору
  end

  test "changing pilot drops the previous session and shows that pilot laps" do
    earlier = TimingSession.create!(
      track: @track, name: "Ранняя сессия", session_type: "track_day",
      started_at: 2.days.ago, status: "finished"
    )
    later = TimingSession.create!(
      track: @track, name: "Поздняя сессия", session_type: "track_day",
      started_at: 1.hour.ago, status: "finished"
    )
    other = Pilot.create!(name: "Второй Пилот", car: "BMW", pilot_class: "Time Attack")
    LapResult.create!(pilot: other, timing_session: earlier, lap_number: 2, session: 1, lap_time: 110.0, is_valid: true)
    LapResult.create!(pilot: other, timing_session: later, lap_number: 1, session: 1, lap_time: 90.0, is_valid: true)

    get results_url, params: { pilot_id: other.id, session_id: @session.id }
    assert_response :success
    assert_select "p", text: /Второй Пилот/
    assert_select "p", text: /Поздняя сессия/
    assert_select "td", text: /1:30.000/
    assert_select "p", text: /Тестовая сессия тайминга/, count: 0
  end

  test "all sessions are ordered by session time then lap number" do
    earlier = TimingSession.create!(
      track: @track, name: "Утренняя", session_type: "track_day",
      started_at: 3.days.ago, status: "finished"
    )
    LapResult.create!(pilot: @pilot, timing_session: earlier, lap_number: 1, session: 1, lap_time: 120.0, is_valid: true)

    get results_url, params: { pilot_id: @pilot.id, session_id: "" }
    assert_response :success
    times = css_select("tbody tr").map { |row| row.css("td")[1].text }
    assert times.index { |text| text.include?("2:00.000") } < times.index { |text| text.include?("1:40.500") }
  end

  test "laps without times do not break the page" do
    @valid_lap.update!(lap_time: nil)
    @slow_valid_lap.update!(lap_time: nil)
    @invalid_lap.update!(lap_time: nil)

    get results_url, params: { pilot_id: @pilot.id, session_id: @session.id }
    assert_response :success
    assert_select "p", text: /график не построен/
  end

  test "best lap ignores invalid laps" do
    get results_url, params: { pilot_id: @pilot.id, session_id: @session.id }
    assert_response :success
    # бейдж «Лучший круг» показывает 100.5 (валидный), а не 99.9 (сбитый)
    assert_select "div.text-yellow-500", text: "1:40.500"
    assert_select "span", text: "★", count: 1
  end
end
