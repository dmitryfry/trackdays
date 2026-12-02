class HomeController < ApplicationController
  def index
    @tracks_count = Track.count
    @listings_count = MarketListing.active.count
    @hero_image = Track.where.not(image_url: [nil, ""]).pick(:image_url)
    @track_names = Track.limit(3).pluck(:name)
  end
end
