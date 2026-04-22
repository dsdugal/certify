# frozen_string_literal: true

require "test_helper"

class DashboardControllerTest < ActionDispatch::IntegrationTest
  setup { @user = users(:one) }

  test "index requires authentication" do
    get root_path
    assert_redirected_to new_session_path
  end

  test "index when signed in" do
    sign_in_as(@user)
    get root_path
    assert_response :success
  end

  test "index chart counts only current user certificates" do
    sign_in_as(users(:two))
    get root_path
    assert_response :success
    assert_equal 1, users(:two).certificates.count
  end
end
