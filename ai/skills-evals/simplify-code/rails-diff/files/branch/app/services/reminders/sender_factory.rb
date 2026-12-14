module Reminders
  # Picks the sender for a reminder channel, so SMS and others can be added later.
  class SenderFactory
    SENDERS = { "email" => EmailSender }.freeze

    def self.for(channel)
      SENDERS.fetch(channel) { raise ArgumentError, "No sender for #{channel}" }.new
    end
  end
end
