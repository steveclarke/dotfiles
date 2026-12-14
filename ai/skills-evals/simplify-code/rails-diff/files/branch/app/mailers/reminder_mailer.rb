class ReminderMailer < ApplicationMailer
  def due
    @reminder = params[:reminder]
    @invoice = @reminder.invoice
    mail to: @reminder.contact, subject: "Reminder: invoice #{@invoice.number} is due"
  end
end
