require "test_helper"

class CrypticSyncControllerTest < ActionDispatch::IntegrationTest
  setup do
    users(:one).update!(role: :admin)
  end

  test "requires authentication to view synchronizations" do
    get synchronizations_path

    assert_redirected_to new_session_path
  end

  test "denies synchronization access to a score editor" do
    sign_in_as(users(:two))

    get synchronizations_path

    assert_redirected_to root_path
    assert_equal "Acceso restringido a administradores.", flash[:alert]
  end

  test "admin can view synchronizations" do
    sign_in_as(users(:one))

    get synchronizations_path

    assert_response :success
  end

  test "score editor cannot trigger synchronization" do
    sign_in_as(users(:two))

    post synchronizations_path

    assert_redirected_to root_path
  end
end
