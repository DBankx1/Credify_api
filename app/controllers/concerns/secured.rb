# Include in any controller that needs an authenticated UserProfile.
# Verifies the Auth0 access token on the request, then loads the
# matching local profile into `current_user_profile`.
#
#   class Api::V1::ProfilesController < Api::V1::BaseController
#     include Secured
#
#     def me
#       render_resource(UserProfileSerializer, current_user_profile)
#     end
#   end
#
# For role-based authorization, call `authorize_user_type!` from an
# action or a `before_action`:
#
#   before_action -> { authorize_user_type!(:admin) }, only: :index
module Secured
  extend ActiveSupport::Concern

  included do
    before_action :authenticate_request!
  end

  private

  attr_reader :current_user_profile

  def authenticate_request!
    payload = Auth0::TokenVerifier.new.verify(bearer_token)
    @current_user_profile = UserProfile.find_by(auth0_user_id: payload["sub"])

    render_errors([ "Unauthorized" ], status: :unauthorized) unless current_user_profile
  rescue Auth0::TokenVerifier::InvalidTokenError => e
    render_errors([ e.message ], status: :unauthorized)
  end

  def bearer_token
    header = request.headers["Authorization"]
    raise Auth0::TokenVerifier::InvalidTokenError, "Missing bearer token" unless header&.start_with?("Bearer ")

    header.split(" ", 2).last
  end

  def authorize_user_type!(*allowed_types)
    return if allowed_types.map(&:to_s).include?(current_user_profile.user_type)

    render_errors([ "Forbidden" ], status: :forbidden)
  end
end
