class InvoiceMailer < ApplicationMailer
  def sent
    @invoice = params[:invoice]
    mail to: @invoice.client.email, subject: "Invoice #{@invoice.number}"
  end
end
