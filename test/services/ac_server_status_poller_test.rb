require "test_helper"

class AcServerStatusPollerTest < ActiveSupport::TestCase
  setup do
    @server = SimServer.create!(
      name: "Pollable Server",
      server_ip: "127.0.0.1",
      http_port: 8081,
      tcp_port: 9600,
      track_name: "ks_moscow",
      capacity: 24,
      online_drivers: 4,
      status: "online"
    )
  end

  def poller_with(body: nil, code: "200")
    AcServerStatusPoller.new(@server, fetcher: ->(_url) { [code, body.to_s] })
  end

  test "parses nested Result payload and updates the server" do
    body = {
      "Result" => {
        "Track" => "ks_igora",
        "TrackConfig" => "fast",
        "NumClients" => 7,
        "MaxClients" => 20
      }
    }.to_json
    poller_with(body: body).poll!

    @server.reload
    assert_equal "online", @server.status
    assert_equal 7, @server.online_drivers
    assert_equal 20, @server.capacity
    assert_equal "ks_igora", @server.track_name
    assert_equal "fast", @server.track_config
  end

  test "parses flat payload too" do
    body = { "online_drivers" => 3, "capacity" => 32, "track" => "ks_nring", "trackConfig" => "default" }.to_json
    poller_with(body: body).poll!

    @server.reload
    assert_equal 3, @server.online_drivers
    assert_equal 32, @server.capacity
    assert_equal "ks_nring", @server.track_name
  end

  test "non-2xx response keeps the last online snapshot" do
    poller_with(code: "503", body: "").poll!
    @server.reload
    assert_equal "online", @server.status
    assert_equal 4, @server.online_drivers
  end

  test "empty body keeps the last online snapshot" do
    poller_with(code: "200", body: "").poll!
    @server.reload
    assert_equal "online", @server.status
    assert_equal 4, @server.online_drivers
  end

  test "network error keeps the last online snapshot without raising" do
    failing = AcServerStatusPoller.new(@server, fetcher: ->(_url) { raise Errno::ECONNREFUSED })
    failing.poll!

    @server.reload
    assert_equal "online", @server.status
    assert_equal 4, @server.online_drivers
  end
end
