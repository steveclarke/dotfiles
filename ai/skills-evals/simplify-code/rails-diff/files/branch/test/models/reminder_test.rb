require "test_helper"

class ReminderTest < ActiveSupport::TestCase
  setup do
    client = Client.create!(name: "Acme", email: "billing@acme.test")
    @invoice = Invoice.create!(client: client, number: "INV-1", total_cents: 10_000)
  end

  test "normalizes the contact address" do
    reminder = @invoice.reminders.create!(contact: "  Pay@Acme.TEST ")
    assert_equal "pay@acme.test", reminder.contact
  end

  test "gets a token when created" do
    assert_predicate @invoice.reminders.create!(contact: "pay@acme.test").token, :present?
  end

  test "for_open_invoices leaves out paid invoices" do
    @invoice.reminders.create!(contact: "pay@acme.test")
    @invoice.paid!
    assert_empty Reminder.for_open_invoices
  end
end
