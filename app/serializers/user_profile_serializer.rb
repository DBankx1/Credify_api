class UserProfileSerializer
  include JSONAPI::Serializer

  set_type :user_profile

  attributes :first_name, :middle_name, :last_name, :email, :user_type,
             :phone, :country, :linkedin_url, :email_verified, :created_at
end
