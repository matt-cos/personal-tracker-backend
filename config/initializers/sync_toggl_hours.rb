Rails.application.config.after_initialize do
  SyncTogglHoursJob.perform_later unless Rails.cache.exist?("toggl/last_week_hours")
rescue ActiveRecord::StatementInvalid
  # Cache table not yet created (e.g. before db:migrate runs)
end

