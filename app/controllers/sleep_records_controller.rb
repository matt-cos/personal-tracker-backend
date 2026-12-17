class SleepRecordsController < ApplicationController
  def index
    render json: SleepRecord.order(:date).as_json(only: %i[ date duration_seconds ])
  end
end
