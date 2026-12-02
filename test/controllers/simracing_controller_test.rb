require "test_helper"

class SimracingControllerTest < ActionDispatch::IntegrationTest
  setup do
    @track = tracks(:one)
    @server = SimServer.create!(
      track: @track,
      name: "TrackDays AC Test Server",
      sim_game: "Assetto Corsa",
      server_ip: "127.0.0.1",
      http_port: 8081,
      tcp_port: 9600,
      track_name: "moscow_raceway",
      capacity: 24,
      online_drivers: 4,
      status: "online",
      password: "secret-trackday-42",
      cm_join_link: "acmanager://race/online/join?ip=127.0.0.1&httpPort=8081&password=secret-trackday-42"
    )
    @mod = SimMod.create!(
      title: "Moscow Raceway Laser Scan",
      mod_type: "track",
      download_url: "https://example.com/mr.zip"
    )
  end

  test "should get servers page" do
    get sim_servers_url
    assert_response :success
    assert_select "h1", text: /Симрейсинг Хаб: Серверы/
    assert_select "h3", text: @server.name
  end

  test "guest does not see server password in HTML" do
    get sim_servers_url
    assert_response :success
    assert_not response.body.include?("secret-trackday-42"), "пароль утёк в HTML-ответ гостю"
    assert_select "span", text: /Пароль — в клубе/
  end

  test "guest is offered login instead of join link for passworded server" do
    get sim_servers_url
    assert_response :success
    assert_not response.body.include?("password="), "join_url с паролем утёк в HTML-ответ гостю"
    assert_select "a[href=?]", login_path, minimum: 1
  end

  test "logged-in user sees server password" do
    user = User.create!(name: "Тестовый Пилот", email: "sim-server-test@example.com", password: "password123", role: "pilot")
    post login_url, params: { email: user.email, password: "password123" }
    get sim_servers_url
    assert_response :success
    assert_select "span", text: /Пароль: secret-trackday-42/
    assert_select "a[href=?]", login_path, count: 0
  end

  test "should get leaderboard page" do
    get sim_leaderboard_url
    assert_response :success
    assert_select "h1", text: /Лидерборд виртуальных времен/
  end

  test "should get mods page" do
    get sim_mods_url
    assert_response :success
    assert_select "h1", text: /Каталог гоночных модификаций/
    assert_select "h3", text: @mod.title
  end

  test "should filter mods by type" do
    get sim_mods_url(type: "track")
    assert_response :success
    assert_select "h3", text: @mod.title
  end
end

class SimracingOfflineServersTest < ActionDispatch::IntegrationTest
  setup do
    @online = SimServer.create!(name: "Онлайн Сервер", server_ip: "1.2.3.4", http_port: 8081, track_name: "ks_moscow", status: "online", online_drivers: 5, capacity: 24)
    @offline = SimServer.create!(name: "Офлайн Сервер", server_ip: "1.2.3.5", http_port: 8082, track_name: "ks_nring", status: "offline", online_drivers: 0, capacity: 24)
  end

  test "offline servers are listed with offline badge" do
    get sim_servers_url
    assert_response :success
    assert_select "h3", text: "Онлайн Сервер"
    assert_select "h3", text: "Офлайн Сервер"
    assert_select "span", text: "OFFLINE"
  end

  test "online server is ordered first" do
    get sim_servers_url
    assert_response :success
    online_pos = response.body.index("Онлайн Сервер")
    offline_pos = response.body.index("Офлайн Сервер")
    assert online_pos < offline_pos, "онлайн-серверы должны идти раньше офлайна"
  end
end
