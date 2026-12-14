require "test_helper"

class SearchControllerTest < ActionDispatch::IntegrationTest
  test "should return html search page" do
    get search_url(q: "Moscow")
    assert_response :success
  end

  test "should return json omnisearch results" do
    get search_url(q: "Moscow"), headers: { "Accept" => "application/json" }
    assert_response :success
    json = JSON.parse(response.body)
    assert json.key?("results")
  end

  test "tracks and events get distinct fragment urls" do
    get search_url(q: "Test Ring"), headers: { "Accept" => "application/json" }
    urls = JSON.parse(response.body)["results"].select { |item| item["type"] == "Автодром" }.map { |item| item["url"] }
    assert_equal 2, urls.uniq.size
    assert urls.all? { |url| url.match?(%r{\A/tracks#track-\d+\z}) }

    get search_url(q: "MyString"), headers: { "Accept" => "application/json" }
    event_urls = JSON.parse(response.body)["results"].select { |item| item["type"] == "Трек-день / Событие" }.map { |item| item["url"] }
    assert_equal 2, event_urls.uniq.size
    assert event_urls.all? { |url| url.match?(%r{\A/calendar#event-\d+\z}) }
  end

  test "html search escapes titles instead of rendering markup" do
    tracks(:one).update!(name: "<img src=x onerror=alert(1)> Ring")
    get search_url(q: "onerror")
    assert_response :success
    assert_includes response.body, "&lt;img src=x onerror=alert(1)&gt; Ring"
    assert_no_match(/<img src=x onerror=alert\(1\)>/, response.body)
  end

  test "omnisearch modal does not interpolate result fields into html" do
    source = File.read(Rails.root.join("app/views/layouts/application.html.erb"))
    refute_match(/\$\{item\.(title|subtitle|url|type)\}/, source)
    assert_includes source, "title.textContent"
    assert_includes source, "link.href = href"
  end
end
