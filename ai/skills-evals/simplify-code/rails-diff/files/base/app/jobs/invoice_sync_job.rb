# Copied invoices to the old accounting system before the move to the current one.
class InvoiceSyncJob < ApplicationJob
  queue_as :default

  def perform(invoice_id)
    invoice = Invoice.find(invoice_id)
    LegacyAccounting::Client.new.push_invoice(number: invoice.number, total_cents: invoice.total_cents)
  end
end
