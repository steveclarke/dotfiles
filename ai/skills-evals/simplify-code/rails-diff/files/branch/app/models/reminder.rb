class Reminder < ApplicationRecord
  CHANNELS = %w[email].freeze

  belongs_to :invoice

  before_validation :normalize_contact
  before_create :generate_token

  validates :channel, inclusion: { in: CHANNELS }
  validates :contact, presence: true

  def self.for_open_invoices
    joins(:invoice).merge(Invoice.open)
  end

  private

  def normalize_contact
    self.contact = contact.to_s.strip.downcase
  end

  def generate_token
    self.token = SecureRandom.hex(20)
  end
end
