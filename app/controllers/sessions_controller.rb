class SessionsController < ApplicationController
  def new
  end

  def create
    user = User.find_by(email: params[:email].to_s.strip.downcase)
    if user&.authenticate(params[:password])
      if user.blocked?
        flash.now[:alert] = "Аккаунт заблокирован администратором."
        render :new, status: :unprocessable_entity
      else
        session[:user_id] = user.id
        redirect_to safe_return_path(params[:return_to]) || root_path, notice: "Добро пожаловать, #{user.name}!"
      end
    else
      flash.now[:alert] = "Неверный email или пароль."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    session[:user_id] = nil
    redirect_to root_path, notice: "Вы успешно вышли из аккаунта."
  end

  private

  def safe_return_path(candidate)
    path = candidate.to_s
    return if path.blank?
    return unless path.start_with?("/") && !path.start_with?("//") && !path.include?("\\")
    uri = URI.parse(path)
    return unless uri.relative? && uri.host.nil?
    path
  rescue URI::InvalidURIError
    nil
  end
end
