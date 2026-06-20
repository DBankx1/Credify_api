module Api
  module V1
    class AuthController < Api::V1::BaseController
      # POST /api/v1/auth/register/client
      def register_client
        form = ClientRegistrationForm.new(registration_params)
        return render_errors(form.errors.full_messages) unless form.valid?

        result = Registrations::ClientRegistrationService.new(form.attributes.symbolize_keys).call
        return render_errors(result.errors, status: result.status) unless result.success?

        render_resource(UserProfileSerializer, result.data, status: result.status)
      end

      # POST /api/v1/auth/login
      def login
        form = LoginForm.new(login_params)
        return render_errors(form.errors.full_messages) unless form.valid?

        result = Authentication::LoginService.new(email: form.email, password: form.password).call
        return render_errors(result.errors, status: result.status) unless result.success?

        render_success(result.data)
      end

      # POST /api/v1/auth/verification_email/resend
      def resend_verification_email
        form = ResendVerificationEmailForm.new(resend_verification_email_params)
        return render_errors(form.errors.full_messages) unless form.valid?

        result = EmailVerifications::ResendService.new(email: form.email).call
        return render_errors(result.errors, status: result.status) unless result.success?

        render_resource(UserProfileSerializer, result.data, meta: { message: "Verification email sent" })
      end

      private

      def registration_params
        params.permit(:first_name, :middle_name, :last_name, :email, :password, :phone, :country, :linkedin_url)
      end

      def login_params
        params.permit(:email, :password)
      end

      def resend_verification_email_params
        params.permit(:email)
      end
    end
  end
end
