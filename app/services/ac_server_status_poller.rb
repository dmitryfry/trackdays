# Опрос статусов сим-серверов через HTTP API AC Server Manager.
#
# Сервис адаптируемый: ожидается JSON с полями онлайна/карты. Известные
# варианты ключей разбираются (AC Server Manager отдаёт и вложенный
# "Result", и плоский JSON). Точный путь API настраивается через
# переменную окружения AC_API_PATH (по умолчанию /api/info).
#
# Любая ошибка сети/парсинга — сервер помечается офлайн без исключений.
class AcServerStatusPoller
  Result = Struct.new(:server, :status, :drivers, :capacity, :track, :config, keyword_init: true)

  DEFAULT_API_PATH = ENV.fetch("AC_API_PATH", "/api/info")

  def self.poll_all!
    SimServer.find_each { |server| new(server).poll! }
  end

  # fetcher инъектится в тестах: ->(url) { [status_code, body] }
  def initialize(server, fetcher: nil, api_path: DEFAULT_API_PATH, timeout: 3)
    @server = server
    @api_path = api_path
    @timeout = timeout
    @fetcher = fetcher || default_fetcher
  end

  def poll!
    code, body = @fetcher.call(api_url)
    if code.to_s.start_with?("2") && body.present?
      apply(parse(body))
    else
      mark_offline
    end
  rescue StandardError
    mark_offline
  ensure
    @server.touch
  end

  private

  def api_url
    "http://#{@server.server_ip}:#{@server.http_port}#{@api_path}"
  end

  def default_fetcher
    lambda do |url|
      uri = URI.parse(url)
      http = Net::HTTP.new(uri.host, uri.port)
      http.open_timeout = @timeout
      http.read_timeout = @timeout
      response = http.get(uri.request_uri.empty? ? "/" : uri.request_uri)
      [response.code, response.body.to_s]
    end
  end

  # Известные варианты представления данных AC Server Manager
  def parse(body)
    json = JSON.parse(body)
    payload = json.is_a?(Hash) ? (json["Result"] || json["result"] || json) : {}

    drivers = int_of(payload, %w[NumClients Clients CurrentClients CurrentPlayerCount online_drivers])
    capacity = int_of(payload, %w[MaxClients Capacity MaxPlayerCount capacity])
    track = string_of(payload, %w[Track TrackName track trackName])
    config = string_of(payload, %w[TrackConfig trackConfig config])

    Result.new(
      server: @server,
      status: "online",
      drivers: drivers,
      capacity: capacity,
      track: track,
      config: config
    )
  end

  def apply(result)
    attrs = { status: "online", online_drivers: result.drivers || @server.online_drivers }
    attrs[:capacity] = result.capacity if result.capacity
    attrs[:track_name] = result.track if result.track.present?
    attrs[:track_config] = result.config if result.config.present?
    @server.update!(attrs)
  end

  def mark_offline
    @server.update!(status: "offline", online_drivers: 0)
  end

  def int_of(payload, keys)
    keys.each do |key|
      value = payload[key] || payload[key.downcase] || payload[key.to_sym]
      return value.to_i if value.present? && value.to_s.match?(/\A\d+\z/)
    end
    nil
  end

  def string_of(payload, keys)
    keys.each do |key|
      value = payload[key] || payload[key.downcase] || payload[key.to_sym]
      return value.to_s if value.present?
    end
    nil
  end
end
