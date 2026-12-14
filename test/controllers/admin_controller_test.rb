require "test_helper"

class AdminControllerTest < ActionDispatch::IntegrationTest
  setup do
    @track = tracks(:one)
    @admin = User.create!(name: "Главный Админ", email: "admin-suite@example.com", password: "password123", role: "admin")
    @pilot = User.create!(name: "Обычный Пилот", email: "pilot-suite@example.com", password: "password123", role: "pilot")
  end

  def login_as(user, password = "password123")
    post login_url, params: { email: user.email, password: password }
  end

  test "guest is redirected to login" do
    get admin_url
    assert_redirected_to login_url
  end

  test "non-admin user is redirected to root" do
    login_as(@pilot)
    get admin_url
    assert_redirected_to root_url
    follow_redirect!
    assert_select "div", text: /только администраторам/
  end

  test "admin sees dashboard with database-derived stats" do
    login_as(@admin)
    get admin_url
    assert_response :success
    assert_select "h1", text: /Панель администратора/
    # метрики из БД: число пилотов рендерится вместо хардкода 142
    assert_match Pilot.count.to_s, response.body
    assert_not response.body.include?("142")
    assert_match "Выручка", response.body
    # в меню админ видит ссылку
    assert_select "a[href=?]", admin_path
  end

  test "admin menu link is hidden from regular users" do
    login_as(@pilot)
    get root_url
    assert_response :success
    assert_select "a[href=?]", admin_path, count: 0
    assert_select "#mobile-menu a[href=?]", admin_path, count: 0
  end

  test "admin link is present in the mobile menu" do
    login_as(@admin)
    get root_url
    assert_response :success
    assert_select "#mobile-menu a[href=?]", admin_path, text: /Админ-панель/
  end

  test "admin creates manual event" do
    login_as(@admin)

    assert_difference("Event.count") do
      post admin_events_url, params: {
        event: {
          track_id: @track.id,
          title: "Клубный трек-день ADM",
          date: Date.tomorrow + 7,
          kind: "track_day",
          status: "scheduled",
          slots_total: 12,
          slots_booked: 0,
          price_rub: 12000,
          organizer: "TrackDays Club"
        }
      }
    end
    assert_redirected_to admin_path

    event = Event.find_by(title: "Клубный трек-день ADM")
    assert_not_nil event
    assert_nil event.source, "ручное событие не должно иметь источник"
  end

  test "admin edits event" do
    event = Event.create!(track: @track, title: "Редактируемое", date: Date.tomorrow + 3, kind: "track_day", status: "scheduled")
    login_as(@admin)

    get edit_admin_event_url(event)
    assert_response :success

    patch admin_event_update_url(event), params: {
      event: { title: "Редактированное событие", slots_total: 25, price_rub: 20000 }
    }
    assert_redirected_to admin_path
    event.reload
    assert_equal "Редактированное событие", event.title
    assert_equal 25, event.slots_total
  end

  test "admin deletes event" do
    event = Event.create!(track: @track, title: "Удаляемое", date: Date.tomorrow + 3, kind: "track_day", status: "scheduled")
    login_as(@admin)

    assert_difference("Event.count", -1) do
      delete admin_event_destroy_url(event)
    end
    assert_redirected_to admin_path
  end

  test "admin deletes event linked to a timing session and a logbook entry" do
    event = Event.create!(track: @track, title: "Связанное событие", date: Date.tomorrow + 4, kind: "track_day", status: "scheduled")
    timing = TimingSession.create!(
      track: @track, event: event, name: "Сессия связанного события",
      session_type: "track_day", started_at: Time.current, status: "finished"
    )
    car = GarageCar.create!(make: "Mazda", model: "MX-5")
    entry = LogbookEntry.create!(garage_car: car, event: event, title: "Запись о связанном событии")
    login_as(@admin)

    assert_difference("Event.count", -1) do
      delete admin_event_destroy_url(event)
    end
    assert_redirected_to admin_path
    assert_nil timing.reload.event_id
    assert_nil entry.reload.event_id
    assert TimingSession.exists?(timing.id)
    assert LogbookEntry.exists?(entry.id)
  end

  test "admin changes user role" do
    login_as(@admin)

    patch admin_user_role_url(@pilot), params: { role: "organizer" }
    assert_redirected_to admin_path
    @pilot.reload
    assert_equal "organizer", @pilot.role
  end

  test "admin cannot change own role" do
    login_as(@admin)
    patch admin_user_role_url(@admin), params: { role: "pilot" }
    assert_redirected_to admin_path
    @admin.reload
    assert_equal "admin", @admin.role
  end

  test "admin cannot set unknown role" do
    login_as(@admin)
    patch admin_user_role_url(@pilot), params: { role: "superhero" }
    assert_redirected_to admin_path
    @pilot.reload
    assert_equal "pilot", @pilot.role
  end

  test "blocked user cannot login" do
    @pilot.update!(blocked: true)

    post login_url, params: { email: @pilot.email, password: "password123" }
    assert_response :unprocessable_entity
    assert_nil session[:user_id]
  end

  test "admin unblocks user" do
    @pilot.update!(blocked: true)
    login_as(@admin)

    patch admin_user_unblock_url(@pilot), params: {}
    @pilot.reload
    assert_not @pilot.blocked?
  end

  test "admin confirms pending booking and customer receives email" do
    previous_smtp = ENV["SMTP_ADDRESS"]
    slot = SimulatorSlot.create!(name: "Риг подтверждения", specs: "DD2", hourly_rate_rub: 1500)
    booking = SimBooking.create!(
      simulator_slot: slot,
      customer_name: "Ожидающий Клиент",
      customer_phone: "+79990001122",
      customer_email: "waiting@example.com",
      booking_date: Date.tomorrow + 2,
      time_slot: "12:00 - 14:00",
      duration_hours: 2
    )
    login_as(@admin)
    ENV["SMTP_ADDRESS"] = "smtp.test"

    patch admin_booking_confirm_url(booking), params: {}
    assert_redirected_to admin_path
    booking.reload
    assert booking.confirmed?

    perform_enqueued_jobs
    mail = ActionMailer::Base.deliveries.find { |m| m.subject.include?("Бронь подтверждена") }
    assert_not_nil mail, "письмо о подтверждении должно отправляться"
    assert_equal ["waiting@example.com"], mail.to
  ensure
    ENV["SMTP_ADDRESS"] = previous_smtp
  end

  test "admin cancels a confirmed booking" do
    slot = SimulatorSlot.create!(name: "Риг подтверждённой отмены", specs: "DD2", hourly_rate_rub: 1500)
    booking = SimBooking.create!(
      simulator_slot: slot,
      customer_name: "Подтверждённый Клиент",
      customer_phone: "+79990001122",
      booking_date: Date.tomorrow + 2,
      time_slot: "14:00 - 16:00",
      duration_hours: 2,
      status: "confirmed"
    )
    login_as(@admin)

    get admin_url
    assert_select "form[action=?]", admin_booking_cancel_path(booking)

    patch admin_booking_cancel_url(booking), params: {}
    assert_redirected_to admin_path
    assert booking.reload.cancelled?
  end

  test "admin confirms a past booking" do
    slot = SimulatorSlot.create!(name: "Риг прошлого подтверждения", specs: "DD2", hourly_rate_rub: 1500)
    booking = SimBooking.create!(
      simulator_slot: slot,
      customer_name: "Прошедший Клиент",
      customer_phone: "+79990001122",
      booking_date: Date.tomorrow,
      time_slot: "12:00 - 14:00",
      duration_hours: 2
    )
    booking.update_column(:booking_date, Date.yesterday)
    login_as(@admin)

    patch admin_booking_confirm_url(booking), params: {}
    assert_redirected_to admin_path
    assert booking.reload.confirmed?
  end

  test "admin cancels a past booking" do
    slot = SimulatorSlot.create!(name: "Риг прошлой отмены", specs: "DD2", hourly_rate_rub: 1500)
    booking = SimBooking.create!(
      simulator_slot: slot,
      customer_name: "Прошедшая Отмена",
      customer_phone: "+79990001122",
      booking_date: Date.tomorrow,
      time_slot: "14:00 - 16:00",
      duration_hours: 2,
      status: "confirmed"
    )
    booking.update_column(:booking_date, Date.yesterday)
    login_as(@admin)

    patch admin_booking_cancel_url(booking), params: {}
    assert_redirected_to admin_path
    assert booking.reload.cancelled?
  end

  test "admin cancels booking" do
    slot = SimulatorSlot.create!(name: "Риг отмены", specs: "DD2", hourly_rate_rub: 1500)
    booking = SimBooking.create!(
      simulator_slot: slot,
      customer_name: "Отменяемый Клиент",
      customer_phone: "+79990001122",
      customer_email: "cancelme@example.com",
      booking_date: Date.tomorrow + 2,
      time_slot: "12:00 - 14:00",
      duration_hours: 2
    )
    login_as(@admin)

    patch admin_booking_cancel_url(booking), params: {}
    assert_redirected_to admin_path
    booking.reload
    assert booking.cancelled?
  end

  test "admin polls sim servers and edits status manually" do
    server = SimServer.create!(name: "Админский Риг", server_ip: "127.0.0.1", http_port: 8099, track_name: "ks_test", status: "online")
    login_as(@admin)

    # опрос недоступного сервера не затирает последний онлайн и не роняет страницу
    post admin_servers_poll_url, params: {}
    assert_redirected_to admin_path
    server.reload
    assert_equal "online", server.status

    # ручной fallback: вернуть в online
    patch admin_server_update_url(server), params: { status: "online", online_drivers: 2 }
    assert_redirected_to admin_path
    server.reload
    assert_equal "online", server.status
    assert_equal 2, server.online_drivers
  end

  test "admin imports lap protocol csv" do
    session = TimingSession.create!(
      track: @track, name: "Импортируемая сессия", session_type: "track_day", started_at: Time.current, status: "finished"
    )
    login_as(@admin)

    assert_difference("LapResult.count", 2) do
      post admin_timing_import_url, params: {
        session_id: session.id,
        protocol_file: fixture_file_upload("timing_protocol.csv", "text/csv")
      }
    end
    assert_redirected_to timing_session_path(session)
    follow_redirect!
    assert_match /Импортировано кругов: 2/, response.body

    session.reload
    assert_equal 2, session.lap_results.count
  end

  test "admin video form posts to the media videos route" do
    login_as(@admin)
    get new_admin_video_url
    assert_response :success
    assert_select "form[action=?]", admin_media_videos_path
    assert_select "h1", text: /Добавить видео/
  end

  test "admin news form posts to the media news route" do
    login_as(@admin)
    get new_admin_news_url
    assert_response :success
    assert_select "form[action=?]", admin_media_news_path
    assert_select "h1", text: /Добавить новость/
  end

  test "admin adds and removes media video" do
    login_as(@admin)

    assert_difference("MediaVideo.count") do
      post admin_media_videos_url, params: {
        media_video: {
          title: "Борт: GT3 на Игоре",
          video_url: "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
          category: "onboard"
        }
      }
    end
    assert_redirected_to videos_path

    video = MediaVideo.find_by(title: "Борт: GT3 на Игоре")
    assert_equal "youtube", video.platform
    assert_equal "https://img.youtube.com/vi/dQw4w9WgXcQ/hqdefault.jpg", video.thumbnail_url

    get videos_url
    assert_response :success
    assert_includes response.body, "Борт: GT3 на Игоре"
    assert_includes response.body, "img.youtube.com"

    assert_difference("MediaVideo.count", -1) do
      delete admin_video_destroy_url(video)
    end
    assert_redirected_to videos_path
  end

  test "admin publishes and removes news article" do
    login_as(@admin)

    assert_difference("Article.count") do
      post admin_media_news_url, params: {
        article: {
          title: "Новость из админки",
          summary: "Краткий лид",
          content: "Полный текст новости, опубликованной через админ-панель."
        }
      }
    end
    assert_redirected_to news_path

    article = Article.find_by(title: "Новость из админки")
    assert_equal "news", article.category
    assert article.published?
    assert_equal @admin.id, article.user_id

    get news_url
    assert_response :success
    assert_includes response.body, "Новость из админки"

    assert_difference("Article.count", -1) do
      delete admin_news_destroy_url(article)
    end
    assert_redirected_to news_path
  end

  test "non-admin cannot access media admin forms" do
    login_as(@pilot)
    get new_admin_video_url
    assert_redirected_to root_url
    post admin_media_videos_url, params: { media_video: { title: "x", video_url: "https://example.com/v" } }
    assert_redirected_to root_url
    get new_admin_news_url
    assert_redirected_to root_url
    post admin_media_news_url, params: { article: { title: "x", content: "y" } }
    assert_redirected_to root_url
  end

  test "admin cannot block admins" do
    @admin2 = User.create!(name: "Второй Админ", email: "admin2-suite@example.com", password: "password123", role: "admin")
    login_as(@admin)

    patch admin_user_block_url(@admin2), params: {}
    assert_redirected_to admin_path
    @admin2.reload
    assert_not @admin2.blocked?
  end
end
