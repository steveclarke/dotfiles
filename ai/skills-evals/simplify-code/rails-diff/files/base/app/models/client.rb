class Client < ApplicationRecord
  has_many :invoices, dependent: :destroy
  has_secure_token :portal_token

  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :name, :email, presence: true
end
