class DashboardController < ApplicationController
  def show
    render json: {
      toggl_hours_last_week: Rails.cache.read("toggl/last_week_hours")
    }
  end
end
