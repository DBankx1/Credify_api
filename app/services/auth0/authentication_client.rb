module Auth0
  # Wraps Auth0's Authentication API for logging users in via the
  # Resource Owner Password Grant (Password Realm).
  class AuthenticationClient
    def initialize
      @connection = Faraday.new(url: Auth0::Settings.base_url) do |f|
        f.request :json
        f.response :json
        f.adapter Faraday.default_adapter
      end
    end

    def login(email:, password:)
      response = connection.post("/oauth/token") do |req|
        req.body = {
          grant_type: "http://auth0.com/oauth/grant-type/password-realm",
          realm: Auth0::Settings.default_connection,
          username: email,
          password: password,
          client_id: Auth0::Settings.client_id,
          client_secret: Auth0::Settings.client_secret,
          scope: "openid profile email"
        }.merge(audience_param)
      end

      handle_response(response)
    end

    private

    attr_reader :connection

    def audience_param
      Auth0::Settings.audience.present? ? { audience: Auth0::Settings.audience } : {}
    end

    def handle_response(response)
      unless response.success?
        message = response.body.is_a?(Hash) ? (response.body["error_description"] || response.body["error"]) : response.body
        raise Auth0::ApiError.new(
          message.presence || "Auth0 login failed",
          status: response.status,
          body: response.body
        )
      end

      response.body
    end
  end
end
