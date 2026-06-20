module Api
  module V1
    class ProfilesController < Api::V1::BaseController
      include Secured

      # GET /api/v1/me
      def me
        render_resource(UserProfileSerializer, current_user_profile)
      end
    end
  end
end
