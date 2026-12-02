class BlogsController < ApplicationController
  before_action :require_user, only: [:new, :create, :create_comment, :toggle_like, :edit, :update, :destroy, :update_comment, :destroy_comment]
  before_action :set_article, only: [:show, :toggle_like, :edit, :update, :destroy, :create_comment]
  before_action :authorize_article_owner, only: [:edit, :update, :destroy]
  before_action :set_comment, only: [:update_comment, :destroy_comment]
  before_action :authorize_comment_owner, only: [:update_comment, :destroy_comment]

  def index
    @category = params[:category]
    @articles = Article.published
    @articles = @articles.by_category(@category) if @category.present?
  end

  def show
    count_view_once
    @comment = Comment.new
  end

  def new
    @article = Article.new
  end

  def create
    @article = current_user.articles.build(article_params)
    @article.published_at = Time.current
    if @article.save
      redirect_to blog_post_path(@article.slug), notice: "Статья успешно опубликована в сообществе!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @article.update(article_params)
      redirect_to blog_post_path(@article.slug), notice: "Статья обновлена."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    title = @article.title
    @article.destroy
    redirect_to blogs_path, notice: "Статья «#{title}» удалена."
  end

  def toggle_like
    like = @article.article_likes.find_by(user: current_user)
    if like
      like.destroy!
      @article.sync_likes_count!
      redirect_to blog_post_path(@article.slug), notice: "Лайк снят."
    else
      @article.article_likes.create!(user: current_user)
      @article.sync_likes_count!
      redirect_to blog_post_path(@article.slug), notice: "Вам понравилась статья!"
    end
  end

  def create_comment
    @comment = @article.comments.build(body: params[:comment][:body], user: current_user)
    if @comment.save
      redirect_to blog_post_path(@article.slug), notice: "Комментарий опубликован!"
    else
      redirect_to blog_post_path(@article.slug), alert: "Текст комментария не может быть пустым."
    end
  end

  def update_comment
    if @comment.update(body: comment_params[:body])
      redirect_to blog_post_path(@comment.article.slug), notice: "Комментарий обновлён."
    else
      redirect_to blog_post_path(@comment.article.slug), alert: "Текст комментария не может быть пустым."
    end
  end

  def destroy_comment
    @comment.destroy!
    redirect_to blog_post_path(@comment.article.slug), notice: "Комментарий удалён."
  end

  private

  def set_article
    @article = Article.find_by!(slug: params[:slug])
  end

  def set_comment
    @comment = Comment.find(params[:id])
  end

  def authorize_article_owner
    unless @article.editable_by?(current_user)
      redirect_to blog_post_path(@article.slug), alert: "Редактировать можно только свои материалы."
    end
  end

  def authorize_comment_owner
    unless @comment.user_id == current_user.id || current_user.role == "admin"
      redirect_to blog_post_path(@comment.article.slug), alert: "Изменять можно только свои комментарии."
    end
  end

  # Счётчик просмотров не растёт от повторных показов в той же сессии
  def count_view_once
    viewed_ids = Array(session[:viewed_article_ids])
    unless viewed_ids.include?(@article.id)
      @article.increment!(:views_count)
      viewed_ids << @article.id
      session[:viewed_article_ids] = viewed_ids.last(200)
    end
  end

  def article_params
    params.require(:article).permit(:title, :category, :summary, :content, :cover_image_url, :cover_image)
  end

  def comment_params
    params.require(:comment).permit(:body)
  end
end
