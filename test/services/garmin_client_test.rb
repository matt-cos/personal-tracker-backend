require "test_helper"

class GarminClientTest < ActiveSupport::TestCase
  # Answers from a queue of [status, body] pairs instead of the network.
  class FakeGarmin < GarminClient
    attr_reader :requests

    def initialize(responses)
      super("my-key\n")
      @responses = responses
      @requests = []
    end

    private

    def send_request(request)
      @requests << request
      status, body = @responses.shift
      response = Net::HTTPResponse::CODE_TO_OBJ.fetch(status.to_s).new("1.1", status.to_s, "")
      response.define_singleton_method(:body) { body }
      response
    end
  end

  test "returns seconds asleep per night and skips nights without data" do
    client = FakeGarmin.new([ [ 200, "token\n" ], nights("2026-12-01" => 12600, "2026-12-02" => nil, "2026-12-03" => 0) ])

    assert_equal({ Date.new(2026, 12, 1) => 12600 }, client.sleep_durations(Date.new(2026, 12, 1), Date.new(2026, 12, 3)))

    token_request, sleep_request = client.requests
    assert_equal "POST", token_request.method
    assert_equal "ApiKey my-key", token_request["Authorization"]
    assert_equal "/sleep-service/sleep/dailySleepSummariesByDate?startDate=2026-12-01&endDate=2026-12-03", sleep_request.path
    assert_equal "Bearer token", sleep_request["Authorization"]
  end

  test "splits long ranges into requests of at most 31 days, sharing one token" do
    client = FakeGarmin.new([ [ 200, "token" ], nights, nights ])
    client.sleep_durations(Date.new(2026, 1, 1), Date.new(2026, 2, 1))

    assert_equal [ nil, "startDate=2026-01-01&endDate=2026-01-31", "startDate=2026-02-01&endDate=2026-02-01" ],
      client.requests.map { |request| request.uri.query }
  end

  test "points at the API key when Garmin rejects it" do
    client = FakeGarmin.new([ [ 401, "" ] ])

    error = assert_raises(RuntimeError) { client.sleep_durations(Date.current, Date.current) }
    assert_match "GARMIN_API_KEY", error.message
  end

  private

  def nights(seconds_by_date = {})
    [ 200, seconds_by_date.map { |date, seconds| { calendarDate: date, sleepTimeSeconds: seconds } }.to_json ]
  end
end
