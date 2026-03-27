require "test_helper"

class Admin::HeadlinesControllerTest < ActionDispatch::IntegrationTest
  test "GET index lists headlines" do
    get admin_headlines_path
    assert_response :success
    assert_select "table"
  end

  test "GET index filters by source" do
    get admin_headlines_path(source: "theonion")
    assert_response :success
  end

  test "GET index filters by active status" do
    get admin_headlines_path(active: "true")
    assert_response :success
  end

  test "PATCH toggle_active toggles headline active status" do
    headline = headlines(:onion_headline)
    assert headline.active?

    patch toggle_active_admin_headline_path(headline)
    assert_response :success

    headline.reload
    assert_not headline.active?

    patch toggle_active_admin_headline_path(headline)
    headline.reload
    assert headline.active?
  end
end
