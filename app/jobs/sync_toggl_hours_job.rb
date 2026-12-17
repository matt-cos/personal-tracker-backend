class SyncTogglHoursJob < ApplicationJob
  queue_as :default

  def perform
    hours = TogglClient.new.last_week_hours
    Rails.cache.write("toggl/last_week_hours", hours, expires_in: 2.hours)
  end
end
