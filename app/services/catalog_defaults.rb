# Справочники, без которых формы маркета и сим-клуба нельзя отправить.
# Полный db:seed их тоже создаёт, но вместе с демо-лотами, поэтому прод получает
# только эти строки отдельной миграцией.
module CatalogDefaults
  CATEGORIES = [
    ["Гоночные автомобили (Track-tools)", "race-cars", 1],
    ["Аренда спортивной техники", "rent-cars", 2],
    ["Запчасти и спортивный тюнинг", "performance-parts", 3],
    ["Колеса и шины (слики / полуслики)", "wheels-and-tires", 4],
    ["Экипировка и безопасность FIA", "safety-and-gear", 5],
    ["Гоночная логистика и прицепы", "logistics-and-trailers", 6]
  ].freeze

  SLOTS = [
    {
      name: "Риг #1 — Fanatec DD2 + тройной 32\"",
      specs: "Podium DD2, пьедал Mega Shifter, кресло Next Level Racing GTtrack, тройной монитор 32\" 1440p.",
      hourly_rate_rub: 1500,
      active: true
    },
    {
      name: "Риг #2 — Simucube 2 Pro + 49\" ультравайд",
      specs: "Simucube 2 Pro, пьедал Heusinkveld Sprint, кресло Trak Racer, Samsung 49\" Odyssey G9.",
      hourly_rate_rub: 1800,
      active: true
    },
    {
      name: "Риг #3 — Moza R12 + VR2",
      specs: "Moza R12, пьедал Moza CRP, VR Pimax 5K Plus, кресло Recaro.",
      hourly_rate_rub: 2500,
      active: true
    }
  ].freeze

  def self.ensure_categories!
    CATEGORIES.each do |name, slug, position|
      MarketCategory.find_or_create_by!(slug: slug) do |record|
        record.name = name
        record.position = position
      end
    end
  end

  def self.ensure_slots!
    SLOTS.each do |attrs|
      SimulatorSlot.find_or_create_by!(name: attrs[:name]) do |slot|
        slot.specs = attrs[:specs]
        slot.hourly_rate_rub = attrs[:hourly_rate_rub]
        slot.active = attrs[:active]
      end
    end
  end
end
