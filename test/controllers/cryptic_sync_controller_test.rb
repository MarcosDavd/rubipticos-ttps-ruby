require "test_helper"

class CrypticSyncControllerTest < ActionDispatch::IntegrationTest
  setup do
    users(:one).update!(role: :admin)
  end

  test "requires authentication to view synchronizations" do
    get admin_synchronizations_path

    assert_redirected_to new_session_path
  end

  test "denies synchronization access to a score editor" do
    sign_in_as(users(:two))

    get admin_synchronizations_path

    assert_response :forbidden
    assert_includes response.body, "Acceso restringido a administradores."
  end

  test "admin can view synchronizations" do
    sign_in_as(users(:one))

    get admin_synchronizations_path

    assert_response :success
  end

  test "score editor cannot trigger synchronization" do
    sign_in_as(users(:two))

    post admin_synchronizations_path

    assert_response :forbidden
    assert_includes response.body, "Acceso restringido a administradores."
  end
end
