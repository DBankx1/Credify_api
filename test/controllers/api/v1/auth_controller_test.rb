require "test_helper"

class Api::V1::AuthControllerTest < ActionDispatch::IntegrationTest
  setup do
    Rails.cache.clear
    stub_request(:post, "https://test.auth0.com/oauth/token")
      .with(body: hash_including(grant_type: "client_credentials"))
      .to_return(
        status: 200,
        body: { access_token: "mgmt-token", expires_in: 3600 }.to_json,
        headers: { "Content-Type" => "application/json" }
      )
  end

  def valid_registration_params
    {
      first_name: "Ada",
      last_name: "Lovelace",
      email: "ada@example.com",
      password: "Sup3rSecret",
      phone: "+1 555 123 4567",
      country: "United Kingdom",
      linkedin_url: "https://www.linkedin.com/in/ada"
    }
  end

  test "register_client creates an Auth0 user and a local client profile" do
    create_stub = stub_request(:post, "https://test.auth0.com/api/v2/users")
      .to_return(
        status: 201,
        body: { user_id: "auth0|abc123", email: "ada@example.com" }.to_json,
        headers: { "Content-Type" => "application/json" }
      )
    verification_stub = stub_request(:post, "https://test.auth0.com/api/v2/jobs/verification-email")
      .to_return(status: 201, body: {}.to_json, headers: { "Content-Type" => "application/json" })

    assert_difference "UserProfile.count", 1 do
      post "/api/v1/auth/register/client", params: valid_registration_params
    end

    assert_response :created
    body = JSON.parse(response.body)
    attributes = body.dig("data", "attributes")
    assert_equal "user_profile", body.dig("data", "type")
    assert_equal "ada@example.com", attributes["email"]
    assert_equal "client", attributes["user_type"]

    profile = UserProfile.find_by(email: "ada@example.com")
    assert_equal "auth0|abc123", profile.auth0_user_id
    assert_requested create_stub
    assert_requested verification_stub
  end

  test "register_client returns validation errors without calling Auth0" do
    post "/api/v1/auth/register/client", params: valid_registration_params.merge(email: "", password: "")

    assert_response :unprocessable_content
    body = JSON.parse(response.body)
    assert_not_empty body["errors"]
    assert_equal 0, UserProfile.count
  end

  test "register_client rolls back the Auth0 user when local save fails" do
    UserProfile.create!(
      first_name: "Existing", last_name: "User", email: "ada@example.com",
      user_type: :client, auth0_user_id: "auth0|existing"
    )

    stub_request(:post, "https://test.auth0.com/api/v2/users")
      .to_return(
        status: 201,
        body: { user_id: "auth0|new" }.to_json,
        headers: { "Content-Type" => "application/json" }
      )
    delete_stub = stub_request(:delete, "https://test.auth0.com/api/v2/users/auth0|new")
      .to_return(status: 204, body: "")

    assert_no_difference "UserProfile.count" do
      post "/api/v1/auth/register/client", params: valid_registration_params
    end

    assert_response :unprocessable_content
    assert_requested delete_stub
  end

  test "register_client returns a bad_gateway error when Auth0 user creation fails" do
    stub_request(:post, "https://test.auth0.com/api/v2/users")
      .to_return(
        status: 409,
        body: { message: "The user already exists." }.to_json,
        headers: { "Content-Type" => "application/json" }
      )

    post "/api/v1/auth/register/client", params: valid_registration_params

    assert_response :bad_gateway
    body = JSON.parse(response.body)
    assert_includes body["errors"].map { |e| e["detail"] }, "The user already exists."
  end

  test "login returns tokens for valid credentials" do
    stub_request(:post, "https://test.auth0.com/oauth/token")
      .with(body: hash_including(grant_type: "http://auth0.com/oauth/grant-type/password-realm"))
      .to_return(
        status: 200,
        body: { access_token: "user-access-token", id_token: "id-token", token_type: "Bearer" }.to_json,
        headers: { "Content-Type" => "application/json" }
      )

    post "/api/v1/auth/login", params: { email: "ada@example.com", password: "Sup3rSecret" }

    assert_response :success
    body = JSON.parse(response.body)
    assert_equal "user-access-token", body.dig("data", "access_token")
  end

  test "login returns unauthorized for invalid credentials" do
    stub_request(:post, "https://test.auth0.com/oauth/token")
      .with(body: hash_including(grant_type: "http://auth0.com/oauth/grant-type/password-realm"))
      .to_return(
        status: 403,
        body: { error: "invalid_grant", error_description: "Wrong email or password." }.to_json,
        headers: { "Content-Type" => "application/json" }
      )

    post "/api/v1/auth/login", params: { email: "ada@example.com", password: "wrong" }

    assert_response :unauthorized
  end

  test "login validates presence of email and password" do
    post "/api/v1/auth/login", params: { email: "", password: "" }

    assert_response :unprocessable_content
  end

  test "resend_verification_email triggers Auth0 job for an unverified user" do
    profile = UserProfile.create!(
      first_name: "Ada", last_name: "Lovelace", email: "ada@example.com",
      user_type: :client, auth0_user_id: "auth0|abc123", email_verified: false
    )

    verification_stub = stub_request(:post, "https://test.auth0.com/api/v2/jobs/verification-email")
      .with(body: { user_id: profile.auth0_user_id }.to_json)
      .to_return(status: 201, body: {}.to_json, headers: { "Content-Type" => "application/json" })

    post "/api/v1/auth/verification_email/resend", params: { email: "ada@example.com" }

    assert_response :success
    body = JSON.parse(response.body)
    assert_equal "Verification email sent", body.dig("meta", "message")
    assert_requested verification_stub
  end

  test "resend_verification_email returns not_found for an unknown email" do
    post "/api/v1/auth/verification_email/resend", params: { email: "missing@example.com" }

    assert_response :not_found
  end
end
