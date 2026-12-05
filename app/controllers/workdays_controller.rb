class WorkdaysController < ApplicationController
  before_action :set_workday, only: %i[ show update destroy ]

  # GET /workdays
  def index
    @workdays = Workday.all

    render json: @workdays
  end

  # GET /workdays/1
  def show
    render json: @workday
  end

  # POST /workdays
  def create
    @workday = Workday.new(workday_params)

    if @workday.save
      render json: @workday, status: :created, location: @workday
    else
      render json: @workday.errors, status: :unprocessable_content
    end
  end

  # PATCH/PUT /workdays/1
  def update
    if @workday.update(workday_params)
      render json: @workday
    else
      render json: @workday.errors, status: :unprocessable_content
    end
  end

  # DELETE /workdays/1
  def destroy
    @workday.destroy!
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_workday
      @workday = Workday.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def workday_params
      params.expect(workday: [ :date, :rating, :note ])
    end
end
