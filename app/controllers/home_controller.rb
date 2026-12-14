class HomeController < ApplicationController
  def index
    @tracks_count = Track.count
    @listings_count = MarketListing.active.count
    @recorded_laps = LapResult.count
    @hero_image = display_image_url(Track.where.not(image_url: [nil, ""]).pick(:image_url))
    @track_names = Track.limit(3).pluck(:name)
    @series_names = Championship.order(:name).pluck(:name)
  end
end
