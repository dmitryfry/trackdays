require "test_helper"

class BookingControllerTest < ActionDispatch::IntegrationTest
  setup do
    @slot = SimulatorSlot.create!(
      name: "Static Rig Beta",
      specs: "Fanatec DD2, Pedals V3, Samsung G9 49\"",
      hourly_rate_rub: 1800,
      active: true
    )
    @user = User.create!(name: "Бронирующий Пилот", email: "booking-user@example.com", password: "password123", role: "pilot")
  end

  test "should get booking page" do
    get booking_url
    assert_response :success
    assert_select "h1", text: /Онлайн-бронирование симуляторов/
    assert_select "h3", text: @slot.name
  end

  test "shows occupancy for selected date" do
    SimBooking.create!(
      simulator_slot: @slot, customer_name: "Занял Риг", customer_phone: "+79990000000",
      booking_date: Date.tomorrow, time_slot: "12:00 - 14:00", duration_hours: 2
    )
    get booking_url, params: { date: Date.tomorrow }
    assert_response :success
    assert_select "span", text: /Есть свободные окна/
    assert_select "div", text: /12:00 - 14:00 — занято/
    assert_select "div", text: /14:00 - 16:00 — свободно/
    assert_select "span", text: /Занят весь день/, count: 0
  end

  test "longer duration marks the overlapping window busy" do
    SimBooking.create!(
      simulator_slot: @slot, customer_name: "Длинная сессия", customer_phone: "+79990000000",
      booking_date: Date.tomorrow, time_slot: "12:00 - 14:00", duration_hours: 3
    )
    get booking_url, params: { date: Date.tomorrow }
    assert_response :success
    assert_select "div", text: /12:00–15:00/
    assert_select "div", text: /14:00 - 16:00 — занято/
  end

  test "invalid date does not crash the page" do
    get booking_url, params: { date: "not-a-date" }
    assert_response :success
    assert_select "p", text: /Дата не распознана/
  end

  test "guest cannot create a booking" do
    assert_no_difference("SimBooking.count") do
      post booking_url, params: {
        sim_booking: {
          simulator_slot_id: @slot.id,
          customer_name: "Гость",
          customer_phone: "+79991234567",
          booking_date: Date.tomorrow,
          time_slot: "16:00 - 18:00",
          duration_hours: 2
        }
      }
    end
    assert_redirected_to login_path(return_to: booking_path)
  end

  test "should create booking in pending status" do
    post login_url, params: { email: @user.email, password: "password123" }
    assert_difference("SimBooking.count") do
      post booking_url, params: {
        sim_booking: {
          simulator_slot_id: @slot.id,
          customer_name: "Иван Петров",
          customer_phone: "+79991234567",
          customer_email: "ivan@example.com",
          booking_date: Date.tomorrow,
          time_slot: "16:00 - 18:00",
          duration_hours: 2,
          with_instructor: "1",
          notes: "Тренировка Смоленского кольца"
        }
      }
    end

    booking = SimBooking.last
    assert_redirected_to booking_path
    assert_equal "Иван Петров", booking.customer_name
    assert_equal 2, booking.duration_hours
    assert_equal true, booking.with_instructor
    assert_equal (1800 * 2) + (1000 * 2), booking.total_price_rub
    assert booking.pending?
  end

  test "booking links to logged-in user" do
    post login_url, params: { email: @user.email, password: "password123" }
    post booking_url, params: {
      sim_booking: {
        simulator_slot_id: @slot.id,
        customer_name: @user.name,
        customer_phone: "+79991234567",
        booking_date: Date.tomorrow,
        time_slot: "16:00 - 18:00",
        duration_hours: 2
      }
    }
    assert_equal @user.id, SimBooking.last.user_id
  end

  test "overlapping booking is rejected with error message" do
    post login_url, params: { email: @user.email, password: "password123" }
    SimBooking.create!(
      simulator_slot: @slot, customer_name: "Первая Бронь", customer_phone: "+79990000001",
      booking_date: Date.tomorrow, time_slot: "16:00 - 18:00", duration_hours: 2
    )
    assert_no_difference("SimBooking.count") do
      post booking_url, params: {
        sim_booking: {
          simulator_slot_id: @slot.id,
          customer_name: "Вторая Попытка",
          customer_phone: "+79990000002",
          booking_date: Date.tomorrow,
          time_slot: "16:00 - 18:00",
          duration_hours: 2
        }
      }
    end
    assert_response :unprocessable_entity
    assert_select "li", text: /уже занят/
  end

  test "booking with email sends request received email" do
    previous = ENV["SMTP_ADDRESS"]
    ENV["SMTP_ADDRESS"] = "smtp.test"
    post login_url, params: { email: @user.email, password: "password123" }
    perform_enqueued_jobs do
      post booking_url, params: {
        sim_booking: {
          simulator_slot_id: @slot.id,
          customer_name: "Мария Смирнова",
          customer_phone: "+79995556677",
          customer_email: "maria@example.com",
          booking_date: Date.tomorrow,
          time_slot: "18:00 - 20:00"
        }
      }
    end
    mail = ActionMailer::Base.deliveries.find { |m| m.subject.include?("Заявка на бронирование принята") }
    assert_not_nil mail, "письмо о принятой заявке должно отправляться"
    assert_equal ["maria@example.com"], mail.to
  ensure
    ENV["SMTP_ADDRESS"] = previous
  end

  test "booking without smtp does not claim the email was sent" do
    previous = ENV["SMTP_ADDRESS"]
    ENV.delete("SMTP_ADDRESS")
    post login_url, params: { email: @user.email, password: "password123" }
    assert_no_enqueued_emails do
      post booking_url, params: {
        sim_booking: {
          simulator_slot_id: @slot.id,
          customer_name: "Без Почты",
          customer_phone: "+79995556677",
          customer_email: "nosmtp@example.com",
          booking_date: Date.tomorrow,
          time_slot: "20:00 - 22:00",
          duration_hours: 1
        }
      }
    end
    assert_redirected_to booking_path
    assert_match(/Письмо не отправлено/, flash[:notice])
    assert_no_match(/письмо отправлено/i, flash[:notice].to_s)
  ensure
    ENV["SMTP_ADDRESS"] = previous
  end

  test "user can cancel own upcoming booking" do
    post login_url, params: { email: @user.email, password: "password123" }
    booking = SimBooking.create!(
      simulator_slot: @slot, customer_name: @user.name, customer_phone: "+79991234567",
      booking_date: Date.tomorrow + 1, time_slot: "12:00 - 14:00", duration_hours: 2, user: @user
    )

    patch booking_cancel_url(booking)
    assert_redirected_to profile_path
    booking.reload
    assert booking.cancelled?
  end

  test "booking form stays closed when the club has no rigs" do
    SimBooking.delete_all
    SimulatorSlot.delete_all
    get booking_url
    assert_response :success
    assert_match "Кокпиты клуба ещё не заведены", response.body
    assert_select "#simulator_slot_id", count: 0
    assert_no_match(/Simucube & Fanatec/, response.body)
  end

  test "user cannot cancel someone else's booking" do
    post login_url, params: { email: @user.email, password: "password123" }
    booking = SimBooking.create!(
      simulator_slot: @slot, customer_name: "Другой Клиент", customer_phone: "+79991234567",
      booking_date: Date.tomorrow + 1, time_slot: "12:00 - 14:00", duration_hours: 2
    )

    patch booking_cancel_url(booking)
    assert_redirected_to profile_path
    booking.reload
    assert_not booking.cancelled?
  end
end
