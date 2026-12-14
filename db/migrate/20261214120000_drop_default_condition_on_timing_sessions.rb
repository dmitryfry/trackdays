class DropDefaultConditionOnTimingSessions < ActiveRecord::Migration[7.0]
  def change
    change_column_default :timing_sessions, :condition, from: "Сухо", to: nil
  end
end
