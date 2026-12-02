class CreateEventRegistrations < ActiveRecord::Migration[7.0]
  def change
    create_table :event_registrations do |t|
      t.references :user, null: false, foreign_key: true
      t.references :event, null: false, foreign_key: true
      t.string :status, default: "active", null: false
      t.timestamps
    end
    add_index :event_registrations, [:user_id, :event_id], unique: true, name: "idx_event_registrations_user_event"
  end
end
