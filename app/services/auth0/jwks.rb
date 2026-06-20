module Auth0
  # Fetches and caches Auth0's JSON Web Key Set, used to verify the
  # signature on access tokens issued by Auth0.
  class Jwks
    CACHE_KEY = "auth0:jwks"
    EXPIRES_IN = 24.hours

    class << self
      def fetch(force: false)
        Rails.cache.delete(CACHE_KEY) if force
        Rails.cache.fetch(CACHE_KEY, expires_in: EXPIRES_IN) { request_jwks }
      end

      private

      def request_jwks
        response = connection.get("/.well-known/jwks.json")

        unless response.success?
          raise Auth0::ApiError.new("Failed to fetch Auth0 JWKS", status: response.status, body: response.body)
        end

        response.body
      end

      def connection
        Faraday.new(url: Auth0::Settings.base_url) do |f|
          f.response :json
          f.adapter Faraday.default_adapter
        end
      end
    end
  end
end
