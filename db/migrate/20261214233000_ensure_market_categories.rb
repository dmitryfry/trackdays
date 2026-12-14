class EnsureMarketCategories < ActiveRecord::Migration[7.0]
  def up
    CatalogDefaults.ensure_categories!
  end

  def down
    # Категории могли получить объявления. Откат их не удаляет.
  end
end
