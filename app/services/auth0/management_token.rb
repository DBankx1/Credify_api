module Auth0
  # Fetches and caches a Client Credentials access token for Auth0's
  # Management API, so we don't request a new one on every call.
  class ManagementToken
    CACHE_KEY = "auth0:management_access_token"
    EXPIRY_BUFFER_SECONDS = 60
    MINIMUM_TTL_SECONDS = 60

    class << self
      def fetch
        Rails.cache.read(CACHE_KEY) || request_and_cache_token
      end

      private

      def request_and_cache_token
        response = connection.post("/oauth/token") do |req|
          req.body = {
            grant_type: "client_credentials",
            client_id: Auth0::Settings.management_client_id,
            client_secret: Auth0::Settings.management_client_secret,
            audience: "#{Auth0::Settings.base_url}/api/v2/"
          }
        end

        unless response.success?
          raise Auth0::ApiError.new(
            "Failed to obtain Auth0 management token",
            status: response.status,
            body: response.body
          )
        end

        token = response.body["access_token"]
        ttl = [ response.body["expires_in"].to_i - EXPIRY_BUFFER_SECONDS, MINIMUM_TTL_SECONDS ].max
        Rails.cache.write(CACHE_KEY, token, expires_in: ttl)
        token
      end

      def connection
        Faraday.new(url: Auth0::Settings.base_url) do |f|
          f.request :json
          f.response :json
          f.adapter Faraday.default_adapter
        end
      end
    end
  end
end
