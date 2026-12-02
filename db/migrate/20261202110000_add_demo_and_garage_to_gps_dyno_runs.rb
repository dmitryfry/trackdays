class AddDemoAndGarageToGpsDynoRuns < ActiveRecord::Migration[7.0]
  def change
    add_column :gps_dyno_runs, :is_demo, :boolean, default: false, null: false
    add_column :gps_dyno_runs, :garage_car_id, :bigint
    add_index :gps_dyno_runs, :garage_car_id
    add_foreign_key :gps_dyno_runs, :garage_cars
  end
end
