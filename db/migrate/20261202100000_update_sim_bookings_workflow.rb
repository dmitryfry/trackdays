class UpdateSimBookingsWorkflow < ActiveRecord::Migration[7.0]
  def change
    add_column :sim_bookings, :user_id, :bigint
    add_index :sim_bookings, :user_id
    add_foreign_key :sim_bookings, :users
    change_column_default :sim_bookings, :status, from: "confirmed", to: "pending"
  end
end
