class Refund < ApplicationRecord
  belongs_to :payment

  validates :amount_cents, numericality: { greater_than: 0 }
  validate :not_more_than_paid

  private

  def not_more_than_paid
    return if amount_cents.to_i <= payment.amount_cents - payment.refunds.where.not(id: id).sum(:amount_cents)

    errors.add(:amount_cents, "is more than what is left of the payment")
  end
end
