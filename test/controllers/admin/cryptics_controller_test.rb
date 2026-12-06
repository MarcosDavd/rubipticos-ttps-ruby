require "test_helper"

class Admin::CrypticsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:one)
    @admin.update!(role: :admin)
  end

  test "requires authentication for the catalog" do
    get admin_cryptics_path

    assert_redirected_to new_session_path
  end

  test "denies catalog access to a score editor" do
    sign_in_as(users(:two))

    get admin_cryptics_path

    assert_response :forbidden
    assert_includes response.body, "Acceso denegado: no sos administrador."
  end

  test "admin can view the catalog" do
    sign_in_as(@admin)

    get admin_cryptics_path

    assert_response :success
    assert_select "tbody tr", count: 2
  end

  test "filters the catalog by text" do
    sign_in_as(@admin)

    get admin_cryptics_path, params: { q: "cr-test-001" }

    assert_response :success
    assert_select "tbody tr", count: 1
    assert_includes response.body, "cr-test-001"
    assert_not_includes response.body, "cr-test-002"
  end

  test "filters by active state" do
    sign_in_as(@admin)
    cryptics(:toro).update!(active: false)

    get admin_cryptics_path, params: { active: "false" }

    assert_response :success
    assert_includes response.body, "cr-test-001"
    assert_not_includes response.body, "cr-test-002"
  end
  test "preserves filters when deactivating a cryptic" do
  sign_in_as(@admin)
  cryptic = cryptics(:toro)
  cryptic.update!(active: true)

  filters = {
    q: cryptic.source_id,
    active: "true",
    cryptic_type_id: cryptic.cryptic_type_id,
    difficulty_id: cryptic.difficulty_id,
    page: "1"
  }

  get admin_cryptics_path, params: filters

  assert_select "form[action=?]", deactivate_admin_cryptic_path(cryptic) do
    assert_select "input[name='q'][value=?]", filters[:q]
    assert_select "input[name='active'][value='true']"
    assert_select "input[name='cryptic_type_id'][value=?]", filters[:cryptic_type_id].to_s
    assert_select "input[name='difficulty_id'][value=?]", filters[:difficulty_id].to_s
    assert_select "input[name='page'][value='1']"
  end

  patch deactivate_admin_cryptic_path(cryptic), params: filters

  assert_redirected_to admin_cryptics_path(filters)
  assert_not cryptic.reload.active?
end
  test "filters by cryptic type" do
    sign_in_as(@admin)

    get admin_cryptics_path, params: { cryptic_type_id: cryptics(:toro).cryptic_type_id }

    assert_response :success
    assert_includes response.body, "cr-test-001"
    assert_not_includes response.body, "cr-test-002"
  end

  test "filters by difficulty" do
    sign_in_as(@admin)

    get admin_cryptics_path, params: { difficulty_id: cryptics(:toro).difficulty_id }

    assert_response :success
    assert_includes response.body, "cr-test-001"
    assert_not_includes response.body, "cr-test-002"
  end

  test "admin can deactivate a cryptic" do
    sign_in_as(@admin)
    cryptic = cryptics(:toro)

    patch deactivate_admin_cryptic_path(cryptic)

    assert_redirected_to admin_cryptics_path
    assert_not cryptic.reload.active?
  end

  test "admin can activate a cryptic" do
    sign_in_as(@admin)
    cryptic = cryptics(:toro)
    cryptic.update!(active: false)

    patch activate_admin_cryptic_path(cryptic)

    assert_redirected_to admin_cryptics_path
    assert cryptic.reload.active?
  end

  test "score editor cannot deactivate a cryptic directly" do
    sign_in_as(users(:two))
    cryptic = cryptics(:toro)

    patch deactivate_admin_cryptic_path(cryptic)

    assert_response :forbidden
    assert_includes response.body, "Acceso denegado: no sos administrador."
    assert cryptic.reload.active?
  end
  test "keeps selected type and difficulty filters" do
  sign_in_as(@admin)
  cryptic = cryptics(:toro)

  get admin_cryptics_path, params: {
    cryptic_type_id: cryptic.cryptic_type_id,
    difficulty_id: cryptic.difficulty_id
  }

  assert_response :success
  assert_select "select[name='cryptic_type_id'] option[selected]",
                text: cryptic.cryptic_type.name
  assert_select "select[name='difficulty_id'] option[selected]",
                text: cryptic.difficulty.name
end
  test "paginates cryptics and preserves filters" do
    sign_in_as(@admin)

    16.times do |index|
      cryptic = cryptics(:toro).dup
      cryptic.source_id = "page-test-#{index}"
      cryptic.active = true
      cryptic.save!
    end

    get admin_cryptics_path, params: { q: "page-test", active: "true" }

    assert_response :success
    assert_select "tbody tr", count: 15
    assert_select "nav.pagy-bootstrap a[href*='q=page-test'][href*='active=true']"

    get admin_cryptics_path, params: { q: "page-test", active: "true", page: 2 }

    assert_response :success
    assert_select "tbody tr", count: 1
  end
  test "admin can view statistics for a cryptic" do
  sign_in_as(@admin)

  get statistics_admin_cryptic_path(cryptics(:toro))

  assert_response :success
  assert_includes response.body, "Estadísticas del críptico"
  assert_includes response.body, "Veces jugado"
  assert_includes response.body, "Tiempo promedio para resolver"
end
end
