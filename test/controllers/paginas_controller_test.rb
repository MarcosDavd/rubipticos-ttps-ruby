require "test_helper"

class PaginasControllerTest < ActionDispatch::IntegrationTest
  test "should get inicio" do
    get root_url
    assert_response :success
  end

  test "should get como_se_juega" do
    get como_se_juega_url
    assert_response :success
  end
end
