require "test_helper"

class UserProfileTest < ActiveSupport::TestCase
  def valid_attributes
    {
      first_name: "Ada",
      last_name: "Lovelace",
      email: "Ada.Lovelace@Example.com",
      user_type: :client,
      auth0_user_id: "auth0|123"
    }
  end

  test "valid with required attributes" do
    assert UserProfile.new(valid_attributes).valid?
  end

  test "downcases and strips email before validation" do
    profile = UserProfile.new(valid_attributes.merge(email: "  Ada@Example.com  "))
    profile.valid?
    assert_equal "ada@example.com", profile.email
  end

  test "invalid without first or last name" do
    profile = UserProfile.new(valid_attributes.merge(first_name: nil))
    assert_not profile.valid?
    assert_includes profile.errors[:first_name], "can't be blank"
  end

  test "invalid with a malformed email" do
    profile = UserProfile.new(valid_attributes.merge(email: "not-an-email"))
    assert_not profile.valid?
    assert_includes profile.errors[:email], "is invalid"
  end

  test "invalid with a duplicate email" do
    UserProfile.create!(valid_attributes)
    duplicate = UserProfile.new(valid_attributes.merge(auth0_user_id: "auth0|456"))
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:email], "has already been taken"
  end

  test "invalid with a duplicate auth0_user_id" do
    UserProfile.create!(valid_attributes)
    duplicate = UserProfile.new(valid_attributes.merge(email: "other@example.com"))
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:auth0_user_id], "has already been taken"
  end

  test "invalid with a malformed linkedin_url" do
    profile = UserProfile.new(valid_attributes.merge(linkedin_url: "https://notlinkedin.com/in/ada"))
    assert_not profile.valid?
    assert_includes profile.errors[:linkedin_url], "is invalid"
  end

  test "valid with a proper linkedin_url" do
    profile = UserProfile.new(valid_attributes.merge(linkedin_url: "https://www.linkedin.com/in/ada"))
    assert profile.valid?
  end

  test "invalid with a malformed phone number" do
    profile = UserProfile.new(valid_attributes.merge(phone: "abc"))
    assert_not profile.valid?
    assert_includes profile.errors[:phone], "is invalid"
  end

  test "exposes admin verifier and client user types" do
    assert_equal %w[admin verifier client], UserProfile.user_types.keys
  end
end
