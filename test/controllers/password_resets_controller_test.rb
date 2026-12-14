require "test_helper"

class PasswordResetsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(name: "Сбрасываемый Пилот", email: "reset-flow@example.com", password: "oldpass123", role: "pilot")
  end

  test "forgot password form is available" do
    get new_password_reset_url
    assert_response :success
    assert_select "h1", text: /Восстановление пароля/
  end

  test "requesting reset for existing email sends reset email" do
    with_smtp do
      perform_enqueued_jobs do
        post password_reset_url, params: { email: @user.email }
      end
    end
    assert_redirected_to login_url
    assert_match(/отправили письмо/, flash[:notice])
    mail = ActionMailer::Base.deliveries.find { |m| m.subject.include?("Восстановление пароля") }
    assert_not_nil mail, "письмо восстановления должно отправляться"
    assert_equal [@user.email], mail.to
    assert_match "password", mail.body.encoded # ссылка со сбросом
  end

  test "without smtp the reset does not claim the email was sent" do
    without_smtp do
      assert_no_enqueued_emails do
        post password_reset_url, params: { email: @user.email }
      end
    end
    assert_redirected_to login_url
    assert_match(/не отправлено/, flash[:notice])
    assert_no_match(/отправили письмо/, flash[:notice].to_s)
  end

  test "requesting reset for unknown email does not reveal account existence" do
    assert_no_enqueued_emails do
      post password_reset_url, params: { email: "nobody@example.com" }
    end
    assert_redirected_to login_url
  end

  test "full reset flow with valid token" do
    raw_token = @user.generate_reset_token!

    get edit_password_reset_url(token: raw_token)
    assert_response :success

    patch password_reset_update_url(raw_token), params: { user: { password: "newpass123", password_confirmation: "newpass123" } }
    assert_redirected_to login_url
    @user.reload
    assert @user.reset_digest.blank?, "токен должен быть одноразовым"

    post login_url, params: { email: @user.email, password: "newpass123" }
    assert_equal @user.id, session[:user_id]

    delete logout_url
    post login_url, params: { email: @user.email, password: "oldpass123" }
    assert_nil session[:user_id], "старый пароль больше не работает"
  end

  test "expired token is rejected" do
    raw_token = @user.generate_reset_token!
    @user.update!(reset_sent_at: (User::RESET_TOKEN_TTL + 15.minutes).ago)
    get edit_password_reset_url(token: raw_token)
    assert_redirected_to new_password_reset_url
  end

  test "invalid token is rejected" do
    get edit_password_reset_url(token: "garbage-token")
    assert_redirected_to new_password_reset_url
  end

  def with_smtp
    previous = ENV["SMTP_ADDRESS"]
    ENV["SMTP_ADDRESS"] = "smtp.test"
    yield
  ensure
    ENV["SMTP_ADDRESS"] = previous
  end

  def without_smtp
    previous = ENV["SMTP_ADDRESS"]
    ENV.delete("SMTP_ADDRESS")
    yield
  ensure
    ENV["SMTP_ADDRESS"] = previous
  end

  test "mismatched password confirmation keeps old password working" do
    raw_token = @user.generate_reset_token!
    patch password_reset_update_url(raw_token), params: { user: { password: "newpass123", password_confirmation: "different" } }
    assert_response :unprocessable_entity

    post login_url, params: { email: @user.email, password: "oldpass123" }
    assert_equal @user.id, session[:user_id]
  end
end
