class RemindersController < ApplicationController
  def index
    @invoice = Invoice.find(params[:invoice_id])
    @reminders = Reminder.order(created_at: :desc).select { |reminder| reminder.invoice_id == @invoice.id }
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end

  def create
    invoice = Invoice.find(params[:invoice_id])
    reminder = invoice.reminders.create!(reminder_params)
    Reminders::SenderFactory.for(reminder.channel).deliver(reminder)
    redirect_to invoice_reminders_path(invoice), notice: "Reminder sent to #{reminder.contact}"
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end

  private

  def reminder_params
    params.require(:reminder).permit(:channel, :contact)
  end
end
