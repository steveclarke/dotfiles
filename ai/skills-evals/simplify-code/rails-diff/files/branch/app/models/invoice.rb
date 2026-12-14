class Invoice < ApplicationRecord
  belongs_to :client
  has_many :payments, dependent: :destroy
  has_many :reminders, dependent: :destroy

  enum :status, { draft: 0, sent: 1, paid: 2 }

  validates :number, presence: true, uniqueness: true
  validates :total_cents, numericality: { greater_than: 0 }

  scope :open, -> { where(status: %i[draft sent]) }
end
