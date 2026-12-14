require "test_helper"

class Reminders::SenderFactoryTest < ActiveSupport::TestCase
  test "returns the email sender" do
    assert_instance_of Reminders::EmailSender, Reminders::SenderFactory.for("email")
  end

  test "rejects unknown channels" do
    assert_raises(ArgumentError) { Reminders::SenderFactory.for("sms") }
  end
end
