module Auth0
  # Verifies the signature, issuer, audience, and expiry of an Auth0-issued
  # RS256 access token, returning its decoded payload (including the
  # Auth0 user id in `sub`).
  class TokenVerifier
    class InvalidTokenError < StandardError; end

    ALGORITHM = "RS256"

    def verify(token)
      raise InvalidTokenError, "Missing bearer token" if token.blank?

      payload, = JWT.decode(token, nil, true, decode_options)
      payload
    rescue JWT::DecodeError => e
      raise InvalidTokenError, e.message
    end

    private

    def decode_options
      {
        algorithms: [ ALGORITHM ],
        iss: "#{Auth0::Settings.base_url}/",
        verify_iss: true,
        aud: Auth0::Settings.audience.presence,
        verify_aud: Auth0::Settings.audience.present?,
        jwks: ->(options) { Auth0::Jwks.fetch(force: options[:invalidate]) }
      }
    end
  end
end
