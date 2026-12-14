class InvoicesController < ApplicationController
  def index
    @invoices = Invoice.includes(:client).order(created_at: :desc)
  end

  def show
    @invoice = Invoice.find(params[:id])
  end

  def create
    invoice = Invoice.create!(params.expect(invoice: %i[client_id number total_cents]))
    InvoiceMailer.with(invoice: invoice).sent.deliver_later
    redirect_to invoice
  end
end
