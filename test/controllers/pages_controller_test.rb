require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "rules page opens with content" do
    get rules_url
    assert_response :success
    assert_select "h1", text: /Регламент трек-дней/
    assert_select "section h2", minimum: 5
  end

  test "safety page opens with content" do
    get safety_url
    assert_response :success
    assert_select "h1", text: /Безопасность на трек-дне/
    assert_select "h2", minimum: 4
  end

  test "contacts page opens with content" do
    get contacts_url
    assert_response :success
    assert_select "h1", text: /Контакты/
    assert_includes response.body, "hello@trackdays.ru"
  end

  test "footer links point to the pages" do
    get root_url
    assert_response :success
    assert_select "footer a[href=?]", rules_path
    assert_select "footer a[href=?]", safety_path
    assert_select "footer a[href=?]", contacts_path
  end
end
