class AddUserIdToMarketListings < ActiveRecord::Migration[7.0]
  def change
    add_column :market_listings, :user_id, :bigint
    add_index :market_listings, :user_id
    add_foreign_key :market_listings, :users
  end
end
