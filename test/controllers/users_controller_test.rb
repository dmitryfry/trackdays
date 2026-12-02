require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  test "should get register page" do
    get register_url
    assert_response :success
  end

  test "registration creates user and sends welcome email" do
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
  end
end
