class ApplicationController < ActionController::Base
  helper_method :current_user, :logged_in?

  def current_user
    # Заблокированные пользователи теряют активные сессии
    @current_user ||= User.where(blocked: false).find_by(id: session[:user_id]) if session[:user_id]
  end

  def logged_in?
    current_user.present?
  end

  def require_user
    unless logged_in?
      redirect_to login_path, alert: "Для выполнения этого действия необходимо войти в систему."
    end
  end

  def require_admin
    unless current_user&.role == "admin"
      redirect_to root_path, alert: "Раздел доступен только администраторам."
    end
  end
end
