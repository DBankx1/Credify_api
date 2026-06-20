module Auth0
  # Thin wrapper around the Auth0 Management API operations we need:
  # creating users, triggering verification emails, and rolling back
  # a user creation if something downstream fails.
  class ManagementClient
    def initialize
      @connection = Faraday.new(url: "#{Auth0::Settings.base_url}/api/v2/") do |f|
        f.request :json
        f.response :json
        f.adapter Faraday.default_adapter
      end
    end

    def create_user(email:, password:)
      response = connection.post("users") do |req|
        authorize!(req)
        req.body = {
          email: email,
          password: password,
          connection: Auth0::Settings.default_connection,
          email_verified: false
        }
      end

      handle_response(response)
    end

    def send_verification_email(user_id:)
      response = connection.post("jobs/verification-email") do |req|
        authorize!(req)
        req.body = { user_id: user_id }
      end

      handle_response(response)
    end

    def delete_user(user_id:)
      response = connection.delete("users/#{CGI.escape(user_id)}") { |req| authorize!(req) }
      handle_response(response, allow_empty_body: true)
    end

    def fetch_user(user_id:)
      response = connection.get("users/#{CGI.escape(user_id)}") { |req| authorize!(req) }
      handle_response(response)
    end

    private

    attr_reader :connection

    def authorize!(request)
      request.headers["Authorization"] = "Bearer #{Auth0::ManagementToken.fetch}"
    end

    def handle_response(response, allow_empty_body: false)
      return {} if allow_empty_body && response.body.blank?

      unless response.success?
        message = response.body.is_a?(Hash) ? response.body["message"] : response.body
        raise Auth0::ApiError.new(
          message.presence || "Auth0 Management API request failed",
          status: response.status,
          body: response.body
        )
      end

      response.body
    end
  end
end
