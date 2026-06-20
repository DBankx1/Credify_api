require "test_helper"

class Api::V1::ProfilesControllerTest < ActionDispatch::IntegrationTest
  setup do
    Rails.cache.clear
    @rsa_key = OpenSSL::PKey::RSA.generate(2048)
    stub_auth0_jwks(@rsa_key)

    @profile = UserProfile.create!(
      first_name: "Ada", last_name: "Lovelace", email: "ada@example.com",
      user_type: :client, auth0_user_id: "auth0|abc123"
    )
  end

  test "returns the authenticated user's profile" do
    token = auth0_access_token(@rsa_key, sub: @profile.auth0_user_id)

    get "/api/v1/me", headers: { "Authorization" => "Bearer #{token}" }

    assert_response :success
    body = JSON.parse(response.body)
    assert_equal "ada@example.com", body.dig("data", "attributes", "email")
  end

  test "rejects requests without a bearer token" do
    get "/api/v1/me"

    assert_response :unauthorized
  end

  test "rejects requests with an expired token" do
    token = auth0_access_token(@rsa_key, sub: @profile.auth0_user_id, exp: 1.hour.ago.to_i)

    get "/api/v1/me", headers: { "Authorization" => "Bearer #{token}" }

    assert_response :unauthorized
  end

  test "rejects a valid token whose subject has no matching profile" do
    token = auth0_access_token(@rsa_key, sub: "auth0|unknown")

    get "/api/v1/me", headers: { "Authorization" => "Bearer #{token}" }

    assert_response :unauthorized
  end
end
