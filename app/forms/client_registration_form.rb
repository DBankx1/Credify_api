# Validates client registration input before we ever call out to Auth0.
class ClientRegistrationForm
  include ActiveModel::Model
  include ActiveModel::Attributes

  PASSWORD_COMPLEXITY_REGEXP = /\A(?=.*[a-z])(?=.*[A-Z])(?=.*\d).+\z/

  attribute :first_name, :string
  attribute :middle_name, :string
  attribute :last_name, :string
  attribute :email, :string
  attribute :password, :string
  attribute :phone, :string
  attribute :country, :string
  attribute :linkedin_url, :string

  validates :first_name, :last_name, presence: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, presence: true, length: { minimum: 8 },
                        format: {
                          with: PASSWORD_COMPLEXITY_REGEXP,
                          message: "must include at least one uppercase letter, one lowercase letter, and one number"
                        }
  validates :phone, format: { with: UserProfile::PHONE_REGEXP }, allow_blank: true
  validates :linkedin_url, format: { with: UserProfile::LINKEDIN_URL_REGEXP }, allow_blank: true
  validates :country, length: { maximum: 100 }, allow_blank: true
end
