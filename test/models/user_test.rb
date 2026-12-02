require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "downcases and strips email" do
    user = User.new(email: " DOWNCASED@EXAMPLE.COM ")
    assert_equal("downcased@example.com", user.email)
  end

    test "rejects invalid email format" do
    user = User.new(email: "this-is-not-an-email")
    user.valid?

    assert_includes user.errors[:email], "no es valido"
  end

  test "accepts valid email format" do
    user = User.new(email: "valid-format-test@example.com")
    user.valid?

    email_error_types = user.errors.details[:email].map { |error| error[:error] }
    assert_not_includes email_error_types, :invalid
  end
    test "rejects a password shorter than six characters" do
    user = User.new(
      email: "short-password@example.com",
      password: "12345",
      password_confirmation: "12345"
    )

    user.valid?

    password_errors = user.errors.details[:password].map { |error| error[:error] }
    assert_includes password_errors, :too_short
  end

  test "accepts a password with exactly six characters" do
    user = User.new(
      email: "six-character-password@example.com",
      password: "123456",
      password_confirmation: "123456"
    )

    assert user.valid?
  end

  test "allows an existing user to remain valid without a new password" do
    user = users(:one)

    assert user.valid?
  end
end
