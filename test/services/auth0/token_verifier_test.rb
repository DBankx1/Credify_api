require "test_helper"

class Auth0::TokenVerifierTest < ActiveSupport::TestCase
  setup do
    Rails.cache.clear
    @rsa_key = OpenSSL::PKey::RSA.generate(2048)
    stub_auth0_jwks(@rsa_key)
  end

  test "returns the payload for a validly signed, unexpired token" do
    token = auth0_access_token(@rsa_key, sub: "auth0|abc123")

    payload = Auth0::TokenVerifier.new.verify(token)

    assert_equal "auth0|abc123", payload["sub"]
  end

  test "raises for a blank token" do
    assert_raises(Auth0::TokenVerifier::InvalidTokenError) { Auth0::TokenVerifier.new.verify(nil) }
  end

  test "raises for an expired token" do
    token = auth0_access_token(@rsa_key, sub: "auth0|abc123", exp: 1.hour.ago.to_i)

    assert_raises(Auth0::TokenVerifier::InvalidTokenError) { Auth0::TokenVerifier.new.verify(token) }
  end

  test "raises for a token signed by an untrusted key" do
    other_key = OpenSSL::PKey::RSA.generate(2048)
    token = JWT.encode(
      { sub: "auth0|abc123", iss: "https://test.auth0.com/", exp: 1.hour.from_now.to_i },
      other_key,
      "RS256",
      { kid: JWT::JWK.new(@rsa_key).kid }
    )

    assert_raises(Auth0::TokenVerifier::InvalidTokenError) { Auth0::TokenVerifier.new.verify(token) }
  end

  test "raises for a token from an unexpected issuer" do
    token = auth0_access_token(@rsa_key, sub: "auth0|abc123", iss: "https://evil.example.com/")

    assert_raises(Auth0::TokenVerifier::InvalidTokenError) { Auth0::TokenVerifier.new.verify(token) }
  end
end
