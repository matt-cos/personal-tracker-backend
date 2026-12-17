require "test_helper"

class SyncGarminSleepJobTest < ActiveJob::TestCase
  class FakeClient
    attr_reader :range

    def initialize(durations) = @durations = durations

    def sleep_durations(from, to)
      @range = from..to
      @durations
    end
  end

  test "adds new nights and updates revised ones" do
    revised = sleep_records(:later)
    client = sync(revised.date => 25000, Date.new(2026, 12, 3) => 12600)

    assert_equal 25000, revised.reload.duration_seconds
    assert_equal 12600, SleepRecord.find_by!(date: "2026-12-03").duration_seconds
    assert_equal 3, SleepRecord.count
    assert_equal 31, client.range.count
    assert_equal Date.current, client.range.last
  end

  test "backfills a year when there are no nights yet" do
    SleepRecord.delete_all

    assert_equal 364, sync({}).range.count
  end

  test "does nothing before Garmin is set up" do
    with_garmin(configured: false, client: nil) { SyncGarminSleepJob.perform_now }

    assert_equal 2, SleepRecord.count
  end

  private

  def sync(durations)
    FakeClient.new(durations).tap do |client|
      with_garmin(configured: true, client: client) { SyncGarminSleepJob.perform_now }
    end
  end

  def with_garmin(configured:, client:)
    GarminClient.define_singleton_method(:configured?) { configured }
    GarminClient.define_singleton_method(:new) { |*| client }
    yield
  ensure
    GarminClient.singleton_class.remove_method(:new)
    GarminClient.define_singleton_method(:configured?) { ENV["GARMIN_API_KEY"].present? }
  end
end
