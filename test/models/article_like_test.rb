require "test_helper"

class ArticleLikeTest < ActiveSupport::TestCase
  setup do
    @user = User.create!(name: "Лайкающий", email: "liker@example.com", password: "password123", role: "pilot")
    @article = Article.create!(
      user: User.create!(name: "Автор", email: "like-author@example.com", password: "password123", role: "pilot"),
      title: "Статья для лайков",
      category: "guide",
      content: "Текст."
    )
  end

  test "one like per user per article" do
    like = ArticleLike.create!(article: @article, user: @user)
    assert like.valid?

    duplicate = ArticleLike.new(article: @article, user: @user)
    assert_not duplicate.valid?
  end

  test "sync_likes_count! reflects real likes" do
    @article.article_likes.create!(user: @user)
    another = User.create!(name: "Второй Лайк", email: "liker2@example.com", password: "password123", role: "pilot")
    @article.article_likes.create!(user: another)
    @article.sync_likes_count!
    assert_equal 2, @article.likes_count

    @article.article_likes.find_by(user: another).destroy!
    @article.sync_likes_count!
    assert_equal 1, @article.likes_count
  end
end
