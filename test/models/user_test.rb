require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "should be valid with valid attributes" do
    user = User.new(
      name: "Алексей Смирнов",
      email: "alex@example.com",
      password: "password123",
      password_confirmation: "password123",
      role: "pilot"
    )
    assert user.valid?
  end

  test "should require unique lowercase email" do
    User.create!(
      name: "Pilot 1",
      email: "test@example.com",
      password: "password123",
      role: "pilot"
    )
    dup = User.new(
      name: "Pilot 2",
      email: "TEST@EXAMPLE.COM",
      password: "password123",
      role: "pilot"
    )
    assert_not dup.valid?
  end

  test "should accept admin role" do
    user = User.new(
      name: "Админ TrackDays",
      email: "admin-seed-test@example.com",
      password: "password123",
      role: "admin"
    )
    assert user.valid?
    assert_equal "Администратор", user.role_title
  end

  test "should reject invalid role" do
    user = User.new(
      name: "Invalid Role",
      email: "role@example.com",
      password: "password123",
      role: "superhero"
    )
    assert_not user.valid?
  end

  test "reset token round-trip and expiry" do
    user = User.create!(
      name: "Reset Me",
      email: "reset-token@example.com",
      password: "password123",
      role: "pilot"
    )
    raw_token = user.generate_reset_token!
    assert user.reset_digest.present?
    assert user.reset_token_valid?(raw_token)
    assert_not user.reset_token_valid?("wrong-token")

    user.update!(reset_sent_at: (User::RESET_TOKEN_TTL + 15.minutes).ago)
    assert_not user.reset_token_valid?(raw_token), "токен должен истекать"
  end
end
