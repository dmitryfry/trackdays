require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @first_user = User.create!(name: "Первый Пользователь", email: "first-user@example.com", password: "password123", role: "pilot")
    @second_user = User.create!(name: "Второй Пользователь", email: "second-user@example.com", password: "password123", role: "pilot")
  end

  test "should get register page" do
    get register_url
    assert_response :success
  end

  test "registration creates user and sends welcome email" do
    previous = ENV["SMTP_ADDRESS"]
    ENV["SMTP_ADDRESS"] = "smtp.test"
    assert_difference("User.count") do
      perform_enqueued_jobs do
        post users_url, params: {
          user: {
            name: "Регистрируемый Пилот",
            email: "register-test@example.com",
            password: "password123",
            password_confirmation: "password123",
            role: "pilot"
          }
        }
      end
    end

    assert_redirected_to profile_path
    mail = ActionMailer::Base.deliveries.find { |m| m.subject.include?("Добро пожаловать в TrackDays") }
    assert_not_nil mail, "письмо приветствия должно отправляться"
    assert_equal ["register-test@example.com"], mail.to
    user = User.find_by!(email: "register-test@example.com")
    assert user.pilot_id.present?
    assert_equal "Регистрируемый Пилот", user.pilot.name
    assert_match(/Письмо с приветствием отправлено/, flash[:notice])
  ensure
    ENV["SMTP_ADDRESS"] = previous
  end

  test "registration without smtp does not claim a welcome email" do
    previous = ENV["SMTP_ADDRESS"]
    ENV.delete("SMTP_ADDRESS")
    assert_no_enqueued_emails do
      post users_url, params: {
        user: {
          name: "Без Почты",
          email: "no-smtp@example.com",
          password: "password123",
          password_confirmation: "password123"
        }
      }
    end
    assert_redirected_to profile_path
    assert_match(/не отправлено/, flash[:notice])
    assert_no_match(/Письмо с приветствием отправлено/, flash[:notice].to_s)
  ensure
    ENV["SMTP_ADDRESS"] = previous
  end

  test "registration ignores role parameter" do
    post users_url, params: {
      user: {
        name: "Хитрый Хакер",
        email: "hacker@example.com",
        password: "password123",
        password_confirmation: "password123",
        role: "organizer"
      }
    }
    user = User.find_by(email: "hacker@example.com")
    assert_not_nil user
    assert_equal "pilot", user.role, "роль при регистрации не должна выбираться пользователем"
  end

  test "profile redirects guests to login" do
    get profile_url
    assert_redirected_to login_url
  end

  test "profile shows current user, not the first user" do
    post login_url, params: { email: @second_user.email, password: "password123" }
    get profile_url
    assert_response :success
    assert_match @second_user.name, response.body
    assert_not response.body.include?(@first_user.name)
  end

  test "profile edit and update" do
    post login_url, params: { email: @second_user.email, password: "password123" }

    get edit_profile_url
    assert_response :success

    patch profile_update_url, params: {
      user: {
        name: "Обновлённый Пилот",
        telegram_username: "@updated",
        bio: "Пилот на Subaru STI",
        avatar_url: "https://example.com/avatar.png"
      }
    }
    assert_redirected_to profile_path
    @second_user.reload
    assert_equal "Обновлённый Пилот", @second_user.name
    assert_equal "@updated", @second_user.telegram_username
    assert_equal "https://example.com/avatar.png", @second_user.avatar_url
  end

  test "profile shows my event registrations block" do
    post login_url, params: { email: @second_user.email, password: "password123" }
    event = events(:one)
    EventRegistration.create!(user: @second_user, event: event)

    get profile_url
    assert_response :success
    assert_select "h2", text: /Мои записи на трек-дни/
    assert_match event.title, response.body
  end

  test "profile update ignores a blank avatar file" do
    post login_url, params: { email: @second_user.email, password: "password123" }

    patch profile_update_url, params: {
      user: {
        name: "Без нового файла",
        telegram_username: "@nofile",
        bio: "Сохранилось без аватара",
        avatar: ""
      }
    }
    assert_redirected_to profile_path
    @second_user.reload
    assert_equal "Без нового файла", @second_user.name
    assert_equal "Сохранилось без аватара", @second_user.bio
    assert_not @second_user.avatar.attached?
  end

  test "profile lists a listing tied only to the user's pilot" do
    post login_url, params: { email: @second_user.email, password: "password123" }
    pilot = Pilot.create!(name: "Пилот кабинета")
    @second_user.update!(pilot: pilot)
    category = MarketCategory.create!(name: "Кабинет", slug: "cabinet-#{SecureRandom.hex(4)}")
    listing = MarketListing.create!(
      market_category: category,
      pilot: pilot,
      deal_type: "sale",
      title: "Лот только пилота",
      description: "Объявление без user_id",
      city: "Москва",
      contact_name: "Пилот"
    )

    get profile_url
    assert_response :success
    assert_match "Лот только пилота", response.body
    assert_select "form[action=?]", market_listing_status_path(listing)
  end

  test "cancelling a registration from the profile stays in the profile" do
    post login_url, params: { email: @second_user.email, password: "password123" }
    event = events(:one)
    EventRegistration.create!(user: @second_user, event: event)

    delete event_unregister_url(event), headers: { "HTTP_REFERER" => profile_url }
    assert_redirected_to profile_url
    assert_equal "cancelled", EventRegistration.find_by!(user: @second_user, event: event).status
  end

  test "password form renders the current password field" do
    post login_url, params: { email: @second_user.email, password: "password123" }

    get edit_profile_password_url
    assert_response :success
    assert_select "input[name=?]", "current_password"
    assert_select "input[name=?]", "user[password]"
    assert_select "input[name=?]", "user[password_confirmation]"
  end

  test "password change requires current password" do
    post login_url, params: { email: @second_user.email, password: "password123" }

    patch profile_password_update_url, params: {
      current_password: "wrong-password",
      user: { password: "newpass123", password_confirmation: "newpass123" }
    }
    assert_response :unprocessable_entity
    @second_user.reload
    assert @second_user.authenticate("password123"), "старый пароль должен работать"

    patch profile_password_update_url, params: {
      current_password: "password123",
      user: { password: "newpass123", password_confirmation: "newpass123" }
    }
    assert_redirected_to profile_path
    @second_user.reload
    assert @second_user.authenticate("newpass123")
    assert_not @second_user.authenticate("password123")
  end
end
