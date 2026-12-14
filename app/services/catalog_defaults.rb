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

  def self.ensure_categories!
    CATEGORIES.each do |name, slug, position|
      MarketCategory.find_or_create_by!(slug: slug) do |record|
        record.name = name
        record.position = position
      end
    end
  end
end
