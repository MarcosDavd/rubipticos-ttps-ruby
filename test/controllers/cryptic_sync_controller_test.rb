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
    assert_select "input[type=url][name='setting[source_url]']", count: 0
    assert_includes response.body, Setting.current.source_url
    assert_select "a[href=?]", edit_admin_settings_path, text: "Guardar URL"
  end

  test "admin can view a deprecated synchronization" do
    sign_in_as(users(:one))
    synchronization = Synchronization.create!(version: "2026-10-19.0", status: "deprecated")

    get admin_synchronization_path(synchronization)

    assert_response :success
    assert_select ".badge", text: "Obsoleta"
  end

  test "admin can update the catalog URL in settings" do
    sign_in_as(users(:one))
    source_url = "https://ecorrons.github.io/cryptics-api/v1/cryptics_with_errors.json"

    patch admin_settings_path,
          params: { setting: { source_url: source_url } }

    assert_redirected_to edit_admin_settings_path
    assert_equal source_url, Setting.current.source_url
  end

  test "admin sees validation errors for an invalid catalog URL in settings" do
    sign_in_as(users(:one))
    original_url = Setting.current.source_url

    patch admin_settings_path,
          params: { setting: { source_url: "" } }

    assert_response :unprocessable_entity
    assert_includes response.body, "URL del catálogo"
    assert_equal original_url, Setting.current.source_url
  end

  test "score editor cannot update the catalog URL in settings" do
    sign_in_as(users(:two))

    patch admin_settings_path,
          params: { setting: { source_url: "https://example.test/catalog.json" } }

    assert_response :forbidden
  end

  test "score editor cannot trigger synchronization" do
    sign_in_as(users(:two))

    post admin_synchronizations_path

    assert_response :forbidden
    assert_includes response.body, "Acceso restringido a administradores."
  end
end
