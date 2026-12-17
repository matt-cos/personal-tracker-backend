class SyncGarminSleepJob < ApplicationJob
  # Re-read recent nights every time: a watch can sync days late, and Garmin
  # revises nights after the fact. 31 days is the most one request can return.
  RECENT_DAYS = 31
  BACKFILL_DAYS = 364

  queue_as :default

  def perform
    unless GarminClient.configured?
      logger.warn "Skipping Garmin sleep sync: GARMIN_API_KEY is not set."
      return
    end

    days = SleepRecord.exists? ? RECENT_DAYS : BACKFILL_DAYS
    save GarminClient.new.sleep_durations(Date.current - (days - 1), Date.current)
    Rails.cache.write("garmin/sleep_synced", true, expires_in: 1.hour)
  end

  private

  def save(durations)
    return if durations.empty?

    rows = durations.map { |date, seconds| { date: date, duration_seconds: seconds } }
    SleepRecord.upsert_all(rows, unique_by: :date)
  end
end
