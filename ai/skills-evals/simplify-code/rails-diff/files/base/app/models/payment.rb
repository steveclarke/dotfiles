class Payment < ApplicationRecord
  belongs_to :invoice
  has_many :refunds, dependent: :destroy

  before_validation :clean_reference

  validates :amount_cents, numericality: { greater_than: 0 }

  private

  def clean_reference
    self.reference = reference.to_s.strip.upcase
  end
end
