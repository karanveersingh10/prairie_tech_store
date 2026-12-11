require "application_system_test_case"

class CheckoutTest < ApplicationSystemTestCase
  test "visitor can browse products" do
    visit root_path
    assert_selector "body"
  end
end
