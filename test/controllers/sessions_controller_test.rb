require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  setup { @user = users(:one) }

  test "new" do
    get new_session_path
    assert_response :success
  end

  test "create with valid credentials" do
    post session_path, params: { email_address: @user.email_address, password: "password" }

    assert_redirected_to root_path
    assert cookies[:session_id]
  end

  test "create seeds sample certificates only when user has none" do
    @user.certificates.delete_all
    assert_difference -> { @user.reload.certificates.count }, 10 do
      post session_path, params: { email_address: @user.email_address, password: "password" }
    end
    assert_redirected_to root_path
  end

  test "create does not add samples when user already has certificates" do
    assert @user.certificates.any?
    assert_no_difference -> { @user.reload.certificates.count } do
      post session_path, params: { email_address: @user.email_address, password: "password" }
    end
  end

  test "create with invalid credentials" do
    post session_path, params: { email_address: @user.email_address, password: "wrong" }

    assert_redirected_to new_session_path
    assert_nil cookies[:session_id]
  end

  test "destroy clears signed-in user certificates" do
    sign_in_as(@user)
    assert @user.certificates.any?

    delete session_path

    assert_redirected_to new_session_path
    assert_empty cookies[:session_id]
    assert_equal 0, @user.reload.certificates.count
  end

  test "destroy only clears signed-in user certificates" do
    two_count = users(:two).certificates.count
    assert_operator two_count, :>, 0

    sign_in_as(@user)
    delete session_path

    assert_equal 0, @user.reload.certificates.count
    assert_equal two_count, users(:two).reload.certificates.count
  end
end
