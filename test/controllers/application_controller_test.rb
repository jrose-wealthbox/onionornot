require "test_helper"

class ApplicationControllerTest < ActionDispatch::IntegrationTest
  test "visiting any page sets a cookie_token cookie" do
    get root_path
    assert cookies[:cookie_token].present?
  end

  test "subsequent visits reuse the same cookie_token" do
    get root_path
    first_token = cookies[:cookie_token]
    get root_path
    assert_equal first_token, cookies[:cookie_token]
  end
end
