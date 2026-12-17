# One night of sleep. `date` is the day you woke up, matching Garmin Connect.
class SleepRecord < ApplicationRecord
  validates :date, presence: true, uniqueness: true
  validates :duration_seconds, numericality: { greater_than: 0 }
end
