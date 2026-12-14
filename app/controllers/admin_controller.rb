class AdminController < ApplicationController
  before_action :require_user, :require_admin
  before_action :set_event, only: [:edit_event, :update_event, :destroy_event]
  before_action :set_user, only: [:update_user_role, :block_user, :unblock_user]

  def index
    @events = Event.includes(:track).order(:date)
    @users = User.order(:created_at)
    @bookings = SimBooking.includes(:simulator_slot, :user).order(booking_date: :asc)
    @stats = {
      upcoming_events: Event.upcoming.count,
      pilots: Pilot.count,
      users: User.where(blocked: false).count,
      bookings: SimBooking.count,
      listings: MarketListing.count,
      registrations: EventRegistration.active.count
    }
    @revenue = SimBooking.confirmed.sum(:total_price_rub)
  end

  def new_event
    @event = Event.new(date: Date.tomorrow, kind: "track_day", status: "scheduled")
    @tracks = Track.order(:name)
  end

  def create_event
    @event = Event.new(event_params)
    if @event.save
      redirect_to admin_path, notice: "Событие «#{@event.title}» создано."
    else
      @tracks = Track.order(:name)
      render :new_event, status: :unprocessable_entity
    end
  end

  def edit_event
    @tracks = Track.order(:name)
  end

  def update_event
    if @event.update(event_params)
      redirect_to admin_path, notice: "Событие «#{@event.title}» обновлено."
    else
      @tracks = Track.order(:name)
      render :edit_event, status: :unprocessable_entity
    end
  end

  def destroy_event
    title = @event.title
    if @event.destroy
      redirect_to admin_path, notice: "Событие «#{title}» удалено."
    else
      redirect_to admin_path, alert: @event.errors.full_messages.presence&.to_sentence || "Не удалось удалить событие «#{title}»."
    end
  rescue ActiveRecord::InvalidForeignKey
    redirect_to admin_path, alert: "Не удалось удалить событие «#{title}»: на него ссылаются другие записи."
  end

  def update_user_role
    if @user == current_user
      return redirect_to admin_path, alert: "Нельзя изменить собственную роль."
    end
    role = params[:role].to_s
    if User::ROLES.include?(role)
      @user.update!(role: role)
      redirect_to admin_path, notice: "Роль пользователя «#{@user.name}» изменена."
    else
      redirect_to admin_path, alert: "Неизвестная роль."
    end
  end

  def block_user
    if @user == current_user || @user.role == "admin"
      return redirect_to admin_path, alert: "Администраторов блокировать нельзя."
    end
    @user.update!(blocked: true)
    redirect_to admin_path, notice: "Пользователь «#{@user.name}» заблокирован."
  end

  def unblock_user
    @user.update!(blocked: false)
    redirect_to admin_path, notice: "Пользователь «#{@user.name}» разблокирован."
  end

  def confirm_booking
    @booking = SimBooking.find(params[:id])
    if @booking.cancelled?
      return redirect_to admin_path, alert: "Отменённую бронь подтверждать нельзя."
    end
    if @booking.update(status: "confirmed")
      BookingMailer.confirmed(@booking).deliver_later if @booking.customer_email.present? && ApplicationMailer.delivery_configured?
      redirect_to admin_path, notice: "Бронь #{@booking.customer_name} подтверждена."
    else
      redirect_to admin_path, alert: @booking.errors.full_messages.to_sentence
    end
  end

  def cancel_booking
    @booking = SimBooking.find(params[:id])
    if @booking.update(status: "cancelled")
      BookingMailer.cancellation(@booking).deliver_later if @booking.customer_email.present? && ApplicationMailer.delivery_configured?
      redirect_to admin_path, notice: "Бронь #{@booking.customer_name} отменена."
    else
      redirect_to admin_path, alert: @booking.errors.full_messages.to_sentence
    end
  end

  # Медиа: добавление видео и новостных статей
  def new_video
    @video = MediaVideo.new(category: "onboard")
    prepare_video_form
  end

  def create_video
    @video = MediaVideo.new(video_params)
    if @video.save
      redirect_to videos_path, notice: "Видео «#{@video.title}» добавлено."
    else
      prepare_video_form
      render :new_video, status: :unprocessable_entity
    end
  end

  def destroy_video
    @video = MediaVideo.find(params[:id])
    @video.destroy
    redirect_to videos_path, notice: "Видео «#{@video.title}» удалено."
  end

  def new_news
    @article = Article.new(category: "news")
  end

  def create_news
    @article = Article.new(
      user: current_user,
      category: "news",
      published: true,
      published_at: Time.current
    )
    @article.assign_attributes(news_params)
    if @article.save
      redirect_to news_path, notice: "Новость «#{@article.title}» опубликована."
    else
      render :new_news, status: :unprocessable_entity
    end
  end

  def destroy_news
    @article = Article.find(params[:id])
    @article.destroy
    redirect_to news_path, notice: "Новость «#{@article.title}» удалена."
  end

  # Ручной опрос AC Server API прямо из админки
  def poll_servers
    AcServerStatusPoller.poll_all!
    counts = SimServer.group(:status).count
    redirect_to admin_path, notice: "Статусы сим-серверов обновлены: #{counts.map { |s, c| "#{s}=#{c}" }.join(', ')}"
  end

  # Fallback: ручное редактирование статуса, если опрос недоступен
  def update_server
    @server = SimServer.find(params[:id])
    status = params[:status].to_s
    if %w[online maintenance offline].include?(status)
      attrs = { status: status }
      attrs[:online_drivers] = params[:online_drivers].to_i if params[:online_drivers].present?
      @server.update!(attrs)
      redirect_to admin_path, notice: "Статус сервера «#{@server.name}» обновлён вручную."
    else
      redirect_to admin_path, alert: "Неизвестный статус сервера."
    end
  end

  # Воспроизводимый путь попадания кругов в БД: CSV-протокол сессии
  def import_laps
    session = TimingSession.find(params[:session_id])
    content = params[:protocol_file].read
    result = TimingProtocolImporter.import(session, content)
    redirect_to timing_session_path(session),
                notice: "Импортировано кругов: #{result.imported}, пропущено: #{result.skipped}, новых пилотов: #{result.created_pilots}"
  rescue StandardError => e
    redirect_to admin_path, alert: "Ошибка импорта протокола: #{e.message}"
  end

  def finish_timing_session
    session = TimingSession.find(params[:id])
    session.update!(status: "finished")
    redirect_to timing_session_path(session), notice: "Сессия «#{session.name}» завершена и снята с эфира."
  end

  private

  def set_event
    @event = Event.find(params[:id])
  end

  def set_user
    @user = User.find(params[:id])
  end

  def prepare_video_form
    @tracks = Track.order(:name)
    @pilots = Pilot.order(:name)
  end

  def video_params
    params.require(:media_video).permit(:title, :video_url, :category, :description, :thumbnail_url, :track_id, :pilot_id)
  end

  def news_params
    params.require(:article).permit(:title, :summary, :content, :cover_image_url)
  end

  def event_params
    params.require(:event).permit(
      :track_id, :title, :date, :kind, :status, :slots_total, :slots_booked,
      :price_rub, :organizer, :source_url
    )
  end
end
