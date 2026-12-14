class MarketController < ApplicationController
  before_action :set_categories
  before_action :require_user, only: [:new, :create]
  before_action :set_listing, only: [:show, :edit, :update, :destroy, :update_status]
  before_action :authorize_listing_owner, only: [:edit, :update, :destroy, :update_status]

  def index
    @categories = MarketCategory.all
    scoped = MarketListing.order(created_at: :desc)
    scoped = scoped.by_category(params[:category_id]) if params[:category_id].present?
    scoped = scoped.by_city(params[:city]) if params[:city].present?
    scoped = scoped.search_query(params[:q]) if params[:q].present?

    @deal_counts = {
      all: scoped.count,
      sale: scoped.sales.count,
      rent: scoped.rents.count,
      want: scoped.wants.count
    }
    @listings = params[:deal_type].present? ? scoped.by_deal_type(params[:deal_type]) : scoped
  end

  def show
    @related_listings = MarketListing.active
                                     .where.not(id: @listing.id)
                                     .where(market_category_id: @listing.market_category_id)
                                     .limit(3)
  end

  def new
    @listing = MarketListing.new
    prepare_form_data
  end

  def create
    @listing = MarketListing.new(listing_params)
    @listing.user = current_user
    if garage_car_allowed? && @listing.save
      redirect_to market_listing_path(@listing), notice: "Объявление успешно опубликовано на маркетплейсе!"
    else
      prepare_form_data
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    prepare_form_data
  end

  def update
    @listing.assign_attributes(listing_params)
    if garage_car_allowed? && @listing.save
      redirect_to market_listing_path(@listing), notice: "Объявление обновлено."
    else
      prepare_form_data
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    title = @listing.title
    @listing.destroy
    redirect_to market_path, notice: "Объявление «#{title}» удалено."
  end

  # Смена статуса без удаления: «продано»/«снято» остаются в истории каталога
  def update_status
    status = params[:status].to_s
    if MarketListing::STATUSES.include?(status)
      if @listing.update(status: status)
        label = { "sold" => "продано", "paused" => "снято", "active" => "возвращено в каталог" }[status]
        redirect_back fallback_location: market_path, notice: "Объявление «#{@listing.title}» — #{label}."
      else
        redirect_back fallback_location: market_path, alert: @listing.errors.full_messages.to_sentence
      end
    else
      redirect_to market_path, alert: "Неизвестный статус."
    end
  end

  private

  def set_listing
    @listing = MarketListing.find(params[:id])
  end

  def authorize_listing_owner
    unless @listing.manageable_by?(current_user)
      redirect_to market_path, alert: "Управлять можно только своими объявлениями."
    end
  end

  def prepare_form_data
    @garage_cars = current_user&.pilot ? current_user.pilot.garage_cars.order(:make, :model) : GarageCar.none
    @pilots = Pilot.all
  end

  def garage_car_allowed?
    return true if @listing.garage_car_id.blank?
    return true if @garage_cars&.exists?(id: @listing.garage_car_id) || current_user&.pilot&.garage_cars&.exists?(id: @listing.garage_car_id)
    @listing.errors.add(:garage_car_id, "можно привязать только свою машину")
    false
  end

  def set_categories
    @categories = MarketCategory.all
  end

  def listing_params
    params.require(:market_listing).permit(
      :market_category_id,
      :pilot_id,
      :garage_car_id,
      :deal_type,
      :title,
      :description,
      :price,
      :currency,
      :price_period,
      :city,
      :contact_name,
      :contact_phone,
      :contact_telegram,
      :image_url,
      :image
    )
  end
end
