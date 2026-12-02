class UserMailer < ApplicationMailer
  def welcome(user)
    @user = user
    mail(to: user.email, subject: "Добро пожаловать в TrackDays!")
  end

  # reset_url передаёт вызывающий код (флоу восстановления пароля — Redmine #164)
  def reset_password(user, reset_url)
    @user = user
    @reset_url = reset_url
    mail(to: user.email, subject: "Восстановление пароля TrackDays")
  end
end
