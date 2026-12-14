require "test_helper"

class ClientTest < ActiveSupport::TestCase
  test "normalizes email" do
    client = Client.new(name: "Acme", email: "  Billing@Acme.TEST ")
    assert_equal "billing@acme.test", client.email
  end
end
