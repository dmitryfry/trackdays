class CreateWikiConversations < ActiveRecord::Migration[7.0]
  def change
    create_table :wiki_conversations do |t|
      t.references :user, null: true, foreign_key: true
      t.string :ip_address
      t.text :question, null: false
      t.text :answer, null: false
      t.timestamps
    end
    add_index :wiki_conversations, [:ip_address, :created_at]
    add_index :wiki_conversations, [:user_id, :created_at]
  end
end
