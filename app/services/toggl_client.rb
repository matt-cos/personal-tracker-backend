require "net/http"
require "json"

class TogglClient
  API_BASE = "https://api.track.toggl.com/api/v9"

  def initialize(api_token = credentials_token)
    @api_token = api_token&.strip
  end

  # Returns total hours (Float) worked during the previous Mon–Sun week.
  def last_week_hours
    start_date, end_date = last_week_range
    entries = fetch_time_entries(start_date, end_date)
    total_seconds = entries.sum { |e| [ e["duration"].to_i, 0 ].max }
    (total_seconds / 3600.0).round(2)
  end

  private

  def last_week_range
    monday = Date.today.prev_week(:monday)
    [ monday.iso8601, (monday + 6).iso8601 ]
  end

  def fetch_time_entries(start_date, end_date)
    get("/me/time_entries", start_date: start_date, end_date: end_date)
  end

  def get(path, params = {})
    uri = URI("#{API_BASE}#{path}")
    uri.query = URI.encode_www_form(params) unless params.empty?

    request = Net::HTTP::Get.new(uri)
    request.basic_auth(@api_token, "api_token")
    request["Content-Type"] = "application/json"

    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) { |http| http.request(request) }

    raise "Toggl API error #{response.code}: #{response.body}" unless response.is_a?(Net::HTTPSuccess)

    JSON.parse(response.body)
  end

  def credentials_token
    Rails.application.credentials.toggl_api_token || ENV["TOGGL_API_TOKEN"]
  end
end
