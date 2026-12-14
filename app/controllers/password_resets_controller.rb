class PasswordResetsController < ApplicationController
  def new
  end

  def create
    user = User.find_by(email: params[:email].to_s.strip.downcase)
    if ApplicationMailer.delivery_configured?
      if user
        raw_token = user.generate_reset_token!
        UserMailer.reset_password(user, edit_password_reset_url(token: raw_token)).deliver_later
      end
      # Одинаковый ответ не раскрывает наличие/отсутствие email в базе
      notice = "Если аккаунт с таким email существует, мы отправили письмо со ссылкой для восстановления."
    else
      notice = "Почта на сервере не настроена, письмо со ссылкой не отправлено."
    end
    redirect_to login_path, notice: notice
  end

  def edit
    @user = User.find_by(reset_digest: token_digest(params[:token]))
    unless @user&.reset_token_valid?(params[:token])
      redirect_to new_password_reset_path, alert: "Ссылка недействительна или истекла. Запросите восстановление заново."
    end
  end

  def update
    @user = User.find_by(reset_digest: token_digest(params[:token]))
    unless @user&.reset_token_valid?(params[:token])
      return redirect_to new_password_reset_path, alert: "Ссылка недействительна или истекла. Запросите восстановление заново."
    end
    if @user.update(password_params)
      @user.clear_reset_token!
      redirect_to login_path, notice: "Пароль обновлён. Войдите с новым паролем."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def token_digest(raw_token)
    Digest::SHA2.hexdigest(raw_token.to_s)
  end

  def password_params
    params.require(:user).permit(:password, :password_confirmation)
  end
end
