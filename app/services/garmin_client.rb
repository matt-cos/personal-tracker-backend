require "net/http"
require "json"

# Garmin Connect Personal API: https://developer.garmin.com/gc-developer-program/personal/personal-api/
# The API key is exchanged for an access token that lasts 24 hours.
class GarminClient
  API_BASE = "https://personal.connectapi.garmin.com"
  TOKEN_PATH = "/personalapitoken-service/personal-api/personal-api-key/token"
  SLEEP_PATH = "/sleep-service/sleep/dailySleepSummariesByDate"
  MAX_DAYS_PER_REQUEST = 31

  def self.configured?
    ENV["GARMIN_API_KEY"].present?
  end

  def initialize(api_key = ENV["GARMIN_API_KEY"])
    @api_key = api_key&.strip
  end

  # Returns { Date => seconds asleep }, leaving out nights Garmin has no data for.
  def sleep_durations(from, to)
    (from..to).each_slice(MAX_DAYS_PER_REQUEST).each_with_object({}) do |days, durations|
      nights = get(SLEEP_PATH, startDate: days.first.iso8601, endDate: days.last.iso8601)

      nights.each do |night|
        seconds = night["sleepTimeSeconds"].to_i
        durations[Date.iso8601(night["calendarDate"])] = seconds if seconds.positive?
      end
    end
  end

  private

  def get(path, params)
    uri = URI("#{API_BASE}#{path}")
    uri.query = URI.encode_www_form(params)
    request = Net::HTTP::Get.new(uri, "Authorization" => "Bearer #{access_token}", "Accept" => "application/json")
    JSON.parse(perform(request))
  end

  # The response is the bare token, not JSON.
  def access_token
    @access_token ||= perform(
      Net::HTTP::Post.new(URI("#{API_BASE}#{TOKEN_PATH}"), "Authorization" => "ApiKey #{@api_key}")
    ).strip
  end

  def perform(request)
    response = send_request(request)
    return response.body if response.is_a?(Net::HTTPSuccess)

    hint = " (is GARMIN_API_KEY valid and unexpired?)" if response.is_a?(Net::HTTPUnauthorized)
    raise "Garmin API error #{response.code} from #{request.uri.path}#{hint}"
  end

  def send_request(request)
    uri = request.uri
    Net::HTTP.start(uri.hostname, uri.port, use_ssl: true, open_timeout: 10, read_timeout: 30) do |http|
      http.request(request)
    end
  end
end
