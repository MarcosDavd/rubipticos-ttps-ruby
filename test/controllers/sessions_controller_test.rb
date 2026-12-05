require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  setup { @user = User.take }

  test "new" do
    get new_session_path
    assert_response :success
  end

  test "create with valid credentials" do
    post session_path, params: { email: @user.email, password: "password" }

    assert_redirected_to home_path
    assert cookies[:session_id]
  end

test "create with invalid credentials" do
  post session_path, params: { email: @user.email, password: "wrong" }

  assert_response :unprocessable_entity
  assert_match "Email o contraseña incorrectos.", response.body
  assert_nil cookies[:session_id]
end

  test "expires an existing session after the user is deactivated" do
    sign_in_as(@user)
    @user.update!(active: false)

    assert_difference -> { @user.sessions.count }, -1 do
      get home_path
    end

    assert_redirected_to new_session_path
    assert_empty cookies[:session_id]
  end

  test "destroy" do
    sign_in_as(User.take)

    delete session_path

    assert_redirected_to new_session_path
    assert_empty cookies[:session_id]
  end

test "does not create a session for an inactive user" do
  @user.update!(active: false)

  post session_path, params: { email: @user.email, password: "password" }

  assert_response :unprocessable_entity
  assert_select "nav", false
  assert_match "Tu cuenta se encuentra desactivada. Contactá a un administrador.", response.body
  assert_nil cookies[:session_id]
end
test "redirects an admin to the cryptic catalog after login" do
  @user.update!(role: :admin)

  post session_path, params: { email: @user.email, password: "password" }

  assert_redirected_to admin_cryptics_path
end
end
