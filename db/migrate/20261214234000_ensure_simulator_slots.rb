class EnsureSimulatorSlots < ActiveRecord::Migration[7.0]
  def up
    CatalogDefaults.ensure_slots!
  end

  def down
    # Риги могли получить брони. Откат их не удаляет.
  end
end