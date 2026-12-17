require "test_helper"

class SleepRecordsControllerTest < ActionDispatch::IntegrationTest
  test "lists nights oldest first" do
    get "/api/sleep_records"

    assert_response :success
    assert_equal [
      { "date" => "2026-11-27", "duration_seconds" => 29880 },
      { "date" => "2026-12-02", "duration_seconds" => 21900 }
    ], response.parsed_body
  end
end
