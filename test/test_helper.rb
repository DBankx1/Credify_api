ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require "webmock/minitest"

WebMock.disable_net_connect!(allow_localhost: true)

# Helpers for issuing fake-but-valid Auth0 access tokens in tests, so we
# can exercise Auth0::TokenVerifier / Secured without hitting Auth0.
module Auth0TestHelpers
  def stub_auth0_jwks(rsa_key)
    jwk = JWT::JWK.new(rsa_key)
    stub_request(:get, "https://test.auth0.com/.well-known/jwks.json").to_return(
      status: 200,
      body: { keys: [ jwk.export(include_private: false) ] }.to_json,
      headers: { "Content-Type" => "application/json" }
    )
    jwk
  end

  def auth0_access_token(rsa_key, sub:, kid: nil, **claims)
    payload = {
      sub: sub,
      iss: "https://test.auth0.com/",
      iat: Time.now.to_i,
      exp: 1.hour.from_now.to_i
    }.merge(claims)

    JWT.encode(payload, rsa_key, "RS256", { kid: kid || JWT::JWK.new(rsa_key).kid })
  end
end

module ActiveSupport
  class TestCase
    include Auth0TestHelpers

    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...
  end
end
