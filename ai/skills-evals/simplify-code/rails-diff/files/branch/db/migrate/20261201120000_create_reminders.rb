class CreateReminders < ActiveRecord::Migration[8.0]
  def change
    create_table :reminders do |t|
      t.references :invoice, null: false, foreign_key: true
      t.string :channel, null: false, default: "email"
      t.string :contact, null: false
      t.string :token, null: false, index: { unique: true }
      t.timestamps
    end
  end
end
