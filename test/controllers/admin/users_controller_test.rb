require "test_helper"

class Admin::UsersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:one)
    @admin.update!(role: :admin)
  end

  test "requires authentication" do
    get admin_users_path

    assert_redirected_to new_session_path
  end

  test "denies access to a score editor" do
    sign_in_as(users(:two))

    get admin_users_path

    assert_response :forbidden
    assert_includes response.body, "Acceso denegado: no sos administrador."
  end

  test "admin can view users" do
    sign_in_as(@admin)

    get admin_users_path

    assert_response :success
  end

  test "admin can create a user" do
    sign_in_as(@admin)

    assert_difference("User.count", 1) do
      post admin_users_path, params: {
        user: {
          email: "new-user@example.com",
          password: "Temporary123!",
          password_confirmation: "Temporary123!",
          role: "score_editor"
        }
      }
    end

    assert_redirected_to admin_users_path
  end

  test "admin cannot demote their own role" do
    sign_in_as(@admin)

    patch admin_user_path(@admin), params: { user: { role: "score_editor" } }

    assert_response :unprocessable_entity
    assert @admin.reload.admin?
  end

  test "admin cannot deactivate their own account" do
    sign_in_as(@admin)

    patch deactivate_admin_user_path(@admin)

    assert_redirected_to admin_users_path
    assert @admin.reload.active?
  end

  test "admin can deactivate another user" do
    sign_in_as(@admin)
    user = users(:two)

    patch deactivate_admin_user_path(user)

    assert_redirected_to admin_users_path
    assert_not user.reload.active?
  end

  test "admin can activate another user" do
    sign_in_as(@admin)
    user = users(:two)
    user.update!(active: false)

    patch activate_admin_user_path(user)

    assert_redirected_to admin_users_path
    assert user.reload.active?
  end
    test "shows a neutral message when the user is submitted unchanged" do
    sign_in_as(@admin)
    user = users(:two)

    patch admin_user_path(user), params: {
      user: {
        email: user.email,
        role: user.role,
        password: "",
        password_confirmation: ""
      }
    }

    assert_redirected_to admin_users_path
    assert_equal "No se realizaron cambios.", flash[:notice]
  end
    test "paginates users with fifteen per page" do
    sign_in_as(@admin)

    14.times do |index|
      User.create!(
        email: "page-user-#{index}@example.com",
        password: "password",
        role: :score_editor
      )
    end

    get admin_users_path

    assert_response :success
    assert_select "tbody tr", count: 15

    get admin_users_path, params: { page: 2 }

    assert_response :success
    assert_select "tbody tr", count: 1
  end
end
