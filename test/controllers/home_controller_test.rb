require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get root_url
    assert_response :success
  end

  test "counters reflect database values" do
    get root_url
    assert_response :success
    assert_match Track.count.to_s, response.body
    assert_match MarketListing.active.count.to_s, response.body
    assert_not response.body.include?("45+"), "хардкод лотов должен быть заменён"
  end

  test "hero uses real track image, no picsum placeholders" do
    get root_url
    assert_response :success
    assert_not response.body.include?("picsum.photos"), "на главной не должно быть picsum"
    assert_not response.body.include?("MaxPowerCars")
    assert_not response.body.include?("RHHCC")
  end

  test "live timing dot stays off without a fresh session" do
    get root_url
    assert_response :success
    assert_no_match(/animate-pulse/, response.body)
    assert_no_match(/bg-emerald-400/, response.body)
  end

  test "home counters do not invent precision or an always-on engineer" do
    get root_url
    assert_response :success
    assert_match "#{LapResult.count}", response.body
    assert_no_match(/0\.001/, response.body)
    if GeminiService.configured?
      assert_match "24/7", response.body
    else
      assert_no_match(/24\/7/, response.body)
      assert_match "Модель не подключена", response.body
    end
  end

  test "menu opens news and videos separately" do
    get root_url
    assert_select "a[href=?]", news_path
    assert_select "a[href=?]", videos_path
  end

  test "destructive confirms run without Turbo loaded" do
    get root_url
    assert_response :success
    assert_match "getAttribute('data-turbo-confirm')", response.body
    assert_match "window.confirm(message)", response.body
  end

  test "header menus open from the button, not only on hover" do
    get root_url
    assert_response :success
    assert_select "[data-nav-dropdown]", count: 2
    assert_select "[data-nav-dropdown-button][aria-haspopup=true][aria-expanded=false]", count: 2
    assert_match "classList.toggle('is-open')", response.body
    assert_match "data-nav-dropdown-panel", response.body
  end
end
