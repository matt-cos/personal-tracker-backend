# Sync when the server boots, so there's data before the first hourly run.
# In development this is the only automatic sync (recurring.yml is production only).
Rails.application.config.after_initialize do
  if defined?(Rails::Server) && GarminClient.configured? && !Rails.cache.exist?("garmin/sleep_synced")
    SyncGarminSleepJob.perform_later
  end
rescue ActiveRecord::StatementInvalid
  # Cache table not yet created (e.g. before db:migrate runs)
end
