class UsersController < ApplicationController
  before_action :require_user, only: [:show, :edit, :update, :edit_password, :update_password]

  def new
    @user = User.new
  end

  def create
    @user = User.new(registration_params)
    if @user.save
      @user.ensure_pilot!
      session[:user_id] = @user.id
      if ApplicationMailer.delivery_configured?
        UserMailer.welcome(@user).deliver_later
        notice = "Регистрация прошла успешно. Письмо с приветствием отправлено."
      else
        notice = "Регистрация прошла успешно. Приветственное письмо не отправлено: почта не настроена."
      end
      redirect_to profile_path, notice: notice
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @user = current_user
  end

  def edit
    @user = current_user
  end

  def update
    @user = current_user
    if @user.update(profile_params)
      redirect_to profile_path, notice: "Профиль обновлён."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def edit_password
    @user = current_user
  end

  def update_password
    @user = current_user
    unless @user.authenticate(params[:current_password].to_s)
      @user.errors.add(:current_password, "неверный текущий пароль")
      return render :edit_password, status: :unprocessable_entity
    end
    if @user.update(password_params)
      redirect_to profile_path, notice: "Пароль изменён."
    else
      render :edit_password, status: :unprocessable_entity
    end
  end

  private

  def registration_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation, :telegram_username, :bio)
  end

  def profile_params
    permitted = params.require(:user).permit(:name, :telegram_username, :bio, :avatar_url, :avatar)
    permitted.delete(:avatar) if blank_avatar?(permitted[:avatar])
    permitted
  end

  def blank_avatar?(avatar)
    return true if avatar.blank?
    avatar.respond_to?(:original_filename) && avatar.original_filename.blank?
  end

  def password_params
    params.require(:user).permit(:password, :password_confirmation)
  end
end
