class CreateArticleLikes < ActiveRecord::Migration[7.0]
  def change
    create_table :article_likes do |t|
      t.references :article, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.timestamps
    end
    add_index :article_likes, [:article_id, :user_id], unique: true, name: "idx_article_likes_article_user"
  end
end
