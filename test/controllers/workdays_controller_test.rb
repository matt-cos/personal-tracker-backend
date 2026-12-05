require "test_helper"

class WorkdaysControllerTest < ActionDispatch::IntegrationTest
  setup do
    @workday = workdays(:one)
  end

  test "should get index" do
    get workdays_url, as: :json
    assert_response :success
  end

  test "should create workday" do
    assert_difference("Workday.count") do
      post workdays_url, params: { workday: { date: @workday.date, note: @workday.note, rating: @workday.rating } }, as: :json
    end

    assert_response :created
  end

  test "should show workday" do
    get workday_url(@workday), as: :json
    assert_response :success
  end

  test "should update workday" do
    patch workday_url(@workday), params: { workday: { date: @workday.date, note: @workday.note, rating: @workday.rating } }, as: :json
    assert_response :success
  end

  test "should destroy workday" do
    assert_difference("Workday.count", -1) do
      delete workday_url(@workday), as: :json
    end

    assert_response :no_content
  end
end
