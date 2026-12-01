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

end
