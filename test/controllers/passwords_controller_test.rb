require "test_helper"

class PasswordsControllerTest < ActionDispatch::IntegrationTest
  setup { @user = User.take }

  test "public password reset routes are unavailable" do
    get "/passwords/new"
    assert_response :not_found

    assert_no_enqueued_emails do
      post "/passwords", params: { email: @user.email }
    end
    assert_response :not_found

    get "/passwords/test-token/edit"
    assert_response :not_found

    assert_no_changes -> { @user.reload.password_digest } do
      put "/passwords/test-token",
          params: {
            password: "new-password",
            password_confirmation: "new-password"
          }
      assert_response :not_found
    end
  end
end
