require "test_helper"

class UserMailerTest < ActionMailer::TestCase
  setup do
    @user = User.create!(name: "Новый Пилот", email: "newpilot@example.com", password: "password123", role: "pilot")
  end

  test "welcome email goes to new user" do
    mail = UserMailer.welcome(@user)
    assert_equal [@user.email], mail.to
    assert_match /Добро пожаловать в TrackDays/, mail.subject
    assert_match @user.name, mail.body.encoded
  end

  test "reset password email contains reset link" do
    mail = UserMailer.reset_password(@user, "https://trackdays.ru/reset_password?token=abc123")
    assert_equal [@user.email], mail.to
    assert_match /Восстановление пароля/, mail.subject
    assert_match "token=abc123", mail.body.encoded
  end
end
