module Reminders
  class EmailSender
    def deliver(reminder)
      ReminderMailer.with(reminder: reminder).due.deliver_later
    end
  end
end
