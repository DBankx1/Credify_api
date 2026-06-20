module EmailVerifications
  # Re-triggers Auth0's hosted "verify your email" email for a user who
  # hasn't yet confirmed their address.
  class ResendService
    def initialize(email:, management_client: Auth0::ManagementClient.new)
      @email = email
      @management_client = management_client
    end

    def call
      profile = UserProfile.find_by(email: email.to_s.downcase.strip)
      return ServiceResult.failure([ "No account found for that email" ], status: :not_found) unless profile
      return ServiceResult.success(profile) if profile.email_verified?

      management_client.send_verification_email(user_id: profile.auth0_user_id)
      ServiceResult.success(profile)
    rescue Auth0::ApiError => e
      ServiceResult.failure([ e.message ], status: :bad_gateway)
    end

    private

    attr_reader :email, :management_client
  end
end
