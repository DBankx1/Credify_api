module Authentication
  # Logs a user in against Auth0 via the Resource Owner Password Grant.
  class LoginService
    def initialize(email:, password:, authentication_client: Auth0::AuthenticationClient.new)
      @email = email
      @password = password
      @authentication_client = authentication_client
    end

    def call
      token_response = authentication_client.login(email: email, password: password)
      token_response.delete("scope")
      ServiceResult.success(token_response)
    rescue Auth0::ApiError
      ServiceResult.failure([ "Invalid email or password" ], status: :unauthorized)
    end

    private

    attr_reader :email, :password, :authentication_client
  end
end
