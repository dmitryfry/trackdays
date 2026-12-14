require "test_helper"

class CatalogDefaultsTest < ActiveSupport::TestCase
  test "market categories are inserted once" do
    MarketListing.delete_all
    MarketCategory.delete_all

    CatalogDefaults.ensure_categories!
    CatalogDefaults.ensure_categories!

    assert_equal CatalogDefaults::CATEGORIES.size, MarketCategory.count
    assert MarketCategory.exists?(slug: "wheels-and-tires")
    assert_equal "Колеса и шины (слики / полуслики)", MarketCategory.find_by!(slug: "wheels-and-tires").name
  end

  test "simulator slots are inserted once" do
    SimulatorSlot.delete_all
    CatalogDefaults.ensure_slots!
    CatalogDefaults.ensure_slots!
    assert_equal CatalogDefaults::SLOTS.size, SimulatorSlot.count
    assert SimulatorSlot.exists?(name: "Риг #2 — Simucube 2 Pro + 49\" ультравайд")
  end
end
