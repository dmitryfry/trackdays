class MarketController < ApplicationController
  before_action :set_categories
  before_action :set_listing, only: [:show, :edit, :update, :destroy, :update_status]
  before_action :authorize_listing_owner, only: [:edit, :update, :destroy, :update_status]

  def index
    @categories = MarketCategory.all
    @listings = MarketListing.order(created_at: :desc)

    @listings = @listings.by_category(params[:category_id]) if params[:category_id].present?
    @listings = @listings.by_deal_type(params[:deal_type]) if params[:deal_type].present?
    @listings = @listings.by_city(params[:city]) if params[:city].present?
    @listings = @listings.search_query(params[:q]) if params[:q].present?

    @deal_counts = {
      all: MarketListing.active.count,
      sale: MarketListing.active.sales.count,
      rent: MarketListing.active.rents.count,
      want: MarketListing.active.wants.count
    }
  end

  def show
    @related_listings = MarketListing.active
                                     .where.not(id: @listing.id)
                                     .where(market_category_id: @listing.market_category_id)
                                     .limit(3)
  end

  def new
    @listing = MarketListing.new
    @garage_cars = GarageCar.all
    @pilots = Pilot.all
  end

  def create
    @listing = MarketListing.new(listing_params)
    @listing.user = current_user if logged_in?
    if @listing.save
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
    if @listing.update(listing_params)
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
      @listing.update!(status: status)
      label = { "sold" => "продано", "paused" => "снято", "active" => "возвращено в каталог" }[status]
      redirect_to market_path, notice: "Объявление «#{@listing.title}» — #{label}."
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
    @garage_cars = GarageCar.all
    @pilots = Pilot.all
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
