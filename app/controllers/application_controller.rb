class ApplicationController < ActionController::Base
  helper_method :current_user, :logged_in?, :live_timing_on_air?, :display_image_url, :catalog_series_label, :tracks_count_label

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

  def live_timing_on_air?
    return @live_timing_on_air if defined?(@live_timing_on_air)

    cutoff = TimingSession::STALE_AFTER.ago
    @live_timing_on_air = TimingSession.where(status: "live").where(
      "COALESCE((SELECT MAX(lap_results.created_at) FROM lap_results WHERE lap_results.timing_session_id = timing_sessions.id), timing_sessions.started_at, timing_sessions.created_at) >= ?",
      cutoff
    ).exists?
  end

  def display_image_url(url)
    value = url.to_s
    return nil if value.blank? || value.include?("picsum.photos")

    value
  end

  def catalog_series_label
    @catalog_series_label ||= Championship.order(:name).pluck(:name).presence&.join(" / ") || "Каталог"
  end

  def tracks_count_label(count = Track.count)
    mod10 = count % 10
    mod100 = count % 100
    word = if mod10 == 1 && mod100 != 11
      "трек"
    elsif (2..4).cover?(mod10) && !(12..14).cover?(mod100)
      "трека"
    else
      "треков"
    end
    "#{count} #{word}"
  end
end
