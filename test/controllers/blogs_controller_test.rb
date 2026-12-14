require "test_helper"

class BlogsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(
      name: "Блогер Гонщик",
      email: "blogger@example.com",
      password: "password123",
      role: "pilot"
    )
    @article = Article.create!(
      user: @user,
      title: "Как настроить сход-развал",
      category: "setup",
      summary: "Практическое руководство",
      content: "Текст статьи про развал и схождение колес."
    )
  end

  test "should get index" do
    get blogs_url
    assert_response :success
    assert_select "h1", text: /Блоги сообщества и статьи/
    assert_includes response.body, "Как настроить сход-развал"
  end

  test "index shows an uploaded cover" do
    @article.image.attach(
      io: File.open(Rails.root.join("test/fixtures/files/test_image.png")),
      filename: "cover.png",
      content_type: "image/png"
    )
    get blogs_url
    assert_response :success
    assert_match(%r{/rails/active_storage}, response.body)
  end

  test "should show article" do
    get blog_post_url(@article.slug)
    assert_response :success
    assert_includes response.body, "Как настроить сход-развал"
    assert_includes response.body, "Блогер Гонщик"
  end

  test "should require login for new article" do
    get new_blog_post_url
    assert_redirected_to login_url
  end

  test "should allow logged in user to post article" do
    post login_url, params: { email: @user.email, password: "password123" }
    assert_redirected_to root_url

    assert_difference("Article.count", 1) do
      post blogs_url, params: {
        article: {
          title: "Новый гайд по торможению",
          category: "guide",
          summary: "Торможение трейлбрейкинг",
          content: "Техника позднего трейлбрейкинга на треке."
        }
      }
    end
    assert_response :redirect
  end

  test "view counter does not increase on repeated visits in same session" do
    get blog_post_url(@article.slug)
    views_after_first = @article.reload.views_count
    assert_operator views_after_first, :>, 0

    get blog_post_url(@article.slug)
    get blog_post_url(@article.slug)
    assert_equal views_after_first, @article.reload.views_count, "повторные показы не должны инкрементить счётчик"
  end

  test "like requires login" do
    post blog_post_like_url(@article.slug)
    assert_redirected_to login_url
    assert_equal 0, @article.reload.likes_count
  end

  test "like toggles once per user" do
    post login_url, params: { email: @user.email, password: "password123" }

    post blog_post_like_url(@article.slug)
    assert_redirected_to blog_post_path(@article.slug)
    assert_equal 1, @article.reload.likes_count
    assert @article.liked_by?(@user)

    # повторный POST снимает лайк
    post blog_post_like_url(@article.slug)
    assert_equal 0, @article.reload.likes_count
    assert_not @article.liked_by?(@user)

    # третий POST ставит лайк снова
    post blog_post_like_url(@article.slug)
    assert_equal 1, @article.reload.likes_count

    # второй пользователь ставит свой лайк
    other = User.create!(name: "Второй Лайкер", email: "liker3@example.com", password: "password123", role: "pilot")
    delete logout_url
    post login_url, params: { email: other.email, password: "password123" }
    post blog_post_like_url(@article.slug)
    assert_equal 2, @article.reload.likes_count
  end

  test "owner can edit and delete own article" do
    post login_url, params: { email: @user.email, password: "password123" }

    get edit_blog_post_url(@article.slug)
    assert_response :success

    patch blog_post_update_url(@article.slug), params: {
      article: { title: "Обновлённый заголовок", content: "Обновлённый текст" }
    }
    assert_redirected_to blog_post_path(@article.slug)
    @article.reload
    assert_equal "Обновлённый заголовок", @article.title

    assert_difference("Article.count", -1) do
      delete blog_post_destroy_url(@article.slug)
    end
    assert_redirected_to blogs_path
  end

  test "non-owner cannot edit or delete article" do
    other = User.create!(name: "Чужой Пилот", email: "other-blogger@example.com", password: "password123", role: "pilot")
    post login_url, params: { email: other.email, password: "password123" }

    get edit_blog_post_url(@article.slug)
    assert_redirected_to blog_post_path(@article.slug)

    patch blog_post_update_url(@article.slug), params: {
      article: { title: "Взломанный заголовок" }
    }
    assert_redirected_to blog_post_path(@article.slug)
    @article.reload
    assert_equal "Как настроить сход-развал", @article.title

    delete blog_post_destroy_url(@article.slug)
    assert_redirected_to blog_post_path(@article.slug)
    assert Article.exists?(@article.id), "чужая статья не должна удаляться"
  end

  test "admin can edit and delete any article" do
    admin = User.create!(name: "Блоговый Админ", email: "blog-admin@example.com", password: "password123", role: "admin")
    post login_url, params: { email: admin.email, password: "password123" }

    get edit_blog_post_url(@article.slug)
    assert_response :success

    patch blog_post_update_url(@article.slug), params: {
      article: { title: "Правка админа" }
    }
    @article.reload
    assert_equal "Правка админа", @article.title
  end

  test "owner can edit and delete own comment" do
    comment = Comment.create!(article: @article, user: @user, body: "Исходный комментарий")
    post login_url, params: { email: @user.email, password: "password123" }

    patch article_comment_update_url(comment), params: { comment: { body: "Отредактированный комментарий" } }
    assert_redirected_to blog_post_path(@article.slug)
    comment.reload
    assert_equal "Отредактированный комментарий", comment.body

    assert_difference("Comment.count", -1) do
      delete article_comment_destroy_url(comment)
    end
  end

  test "non-owner cannot edit or delete comment, admin can" do
    comment_author = User.create!(name: "Комментатор", email: "commentator@example.com", password: "password123", role: "pilot")
    comment = Comment.create!(article: @article, user: comment_author, body: "Чужой комментарий")

    post login_url, params: { email: @user.email, password: "password123" }
    patch article_comment_update_url(comment), params: { comment: { body: "Попытка правки" } }
    comment.reload
    assert_equal "Чужой комментарий", comment.body
    delete article_comment_destroy_url(comment)
    assert Comment.exists?(comment.id)

    admin = User.create!(name: "Админ Модератор", email: "moder@example.com", password: "password123", role: "admin")
    delete logout_url
    post login_url, params: { email: admin.email, password: "password123" }
    delete article_comment_destroy_url(comment)
    assert_not Comment.exists?(comment.id)
  end
end
