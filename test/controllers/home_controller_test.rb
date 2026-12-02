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
  end
end
