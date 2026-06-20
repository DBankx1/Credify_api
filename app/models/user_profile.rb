class UserProfile < ApplicationRecord
  enum :user_type, { admin: 0, verifier: 1, client: 2 }

  PHONE_REGEXP = /\A\+?[0-9\s\-()]{7,20}\z/
  LINKEDIN_URL_REGEXP = %r{\Ahttps?://(www\.)?linkedin\.com/.+\z}i

  before_validation :normalize_email

  validates :first_name, :last_name, presence: true
  validates :email, presence: true, uniqueness: { case_sensitive: false },
                     format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :user_type, presence: true
  validates :auth0_user_id, presence: true, uniqueness: true
  validates :phone, format: { with: PHONE_REGEXP }, allow_blank: true
  validates :linkedin_url, format: { with: LINKEDIN_URL_REGEXP }, allow_blank: true
  validates :country, length: { maximum: 100 }, allow_blank: true

  private

  def normalize_email
    self.email = email.to_s.downcase.strip
  end
end
