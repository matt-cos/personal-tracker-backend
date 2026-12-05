class Workday < ApplicationRecord
  attribute :date, default: -> { Date.current }

  validates :date, presence: true, uniqueness: true
  validates :rating, inclusion: 1..5
end
