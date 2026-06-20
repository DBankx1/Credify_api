module Registrations
  # Registers a new "client" user: creates the identity in Auth0, then
  # persists the local UserProfile. If the local save fails, the Auth0
  # user is rolled back so we never end up with an orphaned Auth0 account.
  class ClientRegistrationService
    def initialize(attributes, management_client: Auth0::ManagementClient.new)
      @attributes = attributes
      @management_client = management_client
    end

    def call
      auth0_user = management_client.create_user(email: attributes[:email], password: attributes[:password])
      profile = build_profile(auth0_user["user_id"])

      unless profile.save
        rollback_auth0_user(auth0_user["user_id"])
        return ServiceResult.failure(profile.errors.full_messages)
      end

      send_verification_email(auth0_user["user_id"])
      ServiceResult.success(profile, status: :created)
    rescue Auth0::ApiError => e
      ServiceResult.failure([ e.message ], status: :bad_gateway)
    end

    private

    attr_reader :attributes, :management_client

    def build_profile(auth0_user_id)
      UserProfile.new(
        first_name: attributes[:first_name],
        middle_name: attributes[:middle_name],
        last_name: attributes[:last_name],
        email: attributes[:email],
        phone: attributes[:phone],
        country: attributes[:country],
        linkedin_url: attributes[:linkedin_url],
        user_type: :client,
        auth0_user_id: auth0_user_id
      )
    end

    def rollback_auth0_user(auth0_user_id)
      management_client.delete_user(user_id: auth0_user_id)
    rescue Auth0::ApiError => e
      Rails.logger.error("Failed to roll back Auth0 user #{auth0_user_id}: #{e.message}")
    end

    def send_verification_email(auth0_user_id)
      management_client.send_verification_email(user_id: auth0_user_id)
    rescue Auth0::ApiError => e
      Rails.logger.warn("Failed to send Auth0 verification email to user #{auth0_user_id}: #{e.message}")
    end
  end
end
