require "test_helper"

class Api::V1::CertificatesTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @token = @user.sessions.create!(user_agent: "test", ip_address: "127.0.0.1").token
    @auth = { "Authorization" => "Bearer #{@token}" }
  end

  test "index without token returns unauthorized" do
    get api_v1_certificates_url
    assert_response :unauthorized
  end

  test "index returns certificates" do
    get api_v1_certificates_url, headers: @auth
    assert_response :success
    body = JSON.parse(response.body)
    assert_equal 3, body.size
  end

  test "index filters by status" do
    get api_v1_certificates_url, params: { status: "active" }, headers: @auth
    assert_response :success
    body = JSON.parse(response.body)
    assert_equal [ certificates(:one).id ], body.map { |c| c["id"] }

    get api_v1_certificates_url, params: { status: "expired" }, headers: @auth
    assert_response :success
    body = JSON.parse(response.body)
    assert_equal [ certificates(:two).id ], body.map { |c| c["id"] }

    get api_v1_certificates_url, params: { status: "revoked" }, headers: @auth
    assert_response :success
    body = JSON.parse(response.body)
    assert_equal [ certificates(:revoked_future).id ], body.map { |c| c["id"] }
  end

  test "index rejects invalid status" do
    get api_v1_certificates_url, params: { status: "bogus" }, headers: @auth
    assert_response :bad_request
  end

  test "create show update destroy" do
    post api_v1_certificates_url,
      params: {
        certificate: {
          hostname: "new.example.com",
          issuer: "CA",
          not_before: 1.day.ago.iso8601,
          not_after: 1.year.from_now.iso8601
        }
      },
      headers: @auth.merge("Content-Type" => "application/json"),
      as: :json
    assert_response :created
    id = JSON.parse(response.body)["id"]

    get api_v1_certificate_url(id), headers: @auth
    assert_response :success
    show = JSON.parse(response.body)
    assert_equal "new.example.com", show["hostname"]
    assert_equal false, show["revoked"]
    assert_nil show["revoked_at"]

    patch api_v1_certificate_url(id),
      params: { certificate: { hostname: "updated.example.com", revoked_at: Time.zone.parse("2026-02-01T12:00:00Z").iso8601 } },
      headers: @auth.merge("Content-Type" => "application/json"),
      as: :json
    assert_response :success
    updated = JSON.parse(response.body)
    assert_equal "updated.example.com", updated["hostname"]
    assert_equal true, updated["revoked"]
    assert updated["revoked_at"].present?

    patch api_v1_certificate_url(id),
      params: { certificate: { revoked_at: nil } },
      headers: @auth.merge("Content-Type" => "application/json"),
      as: :json
    assert_response :success
    cleared = JSON.parse(response.body)
    assert_equal false, cleared["revoked"]
    assert_nil cleared["revoked_at"]

    assert_difference("Certificate.count", -1) do
      delete api_v1_certificate_url(id), headers: @auth
    end
    assert_response :no_content
  end

  test "session create returns token" do
    post api_v1_session_url, params: { email_address: @user.email_address, password: "password" }, as: :json
    assert_response :created
    assert JSON.parse(response.body)["token"].present?
  end

  test "session create rejects bad password" do
    post api_v1_session_url, params: { email_address: @user.email_address, password: "wrong" }, as: :json
    assert_response :unauthorized
  end

  test "cannot access another user certificate by id" do
    other = certificates(:owned_by_two)
    get api_v1_certificate_url(other), headers: @auth
    assert_response :not_found
  end

  test "bearer session rejects expired token" do
    session_record = @user.sessions.create!(user_agent: "test", ip_address: "127.0.0.1")
    token = session_record.token
    session_record.update_columns(expires_at: 1.day.ago)

    get api_v1_certificates_url, headers: { "Authorization" => "Bearer #{token}" }
    assert_response :unauthorized
    assert_not Session.exists?(session_record.id)
  end

  test "session destroy revokes bearer token" do
    delete api_v1_session_url, headers: @auth
    assert_response :no_content

    get api_v1_certificates_url, headers: @auth
    assert_response :unauthorized
  end

  test "session destroy without token is unauthorized" do
    delete api_v1_session_url
    assert_response :unauthorized
  end
end
