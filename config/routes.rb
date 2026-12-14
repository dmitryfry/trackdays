Rails.application.routes.draw do
  root "home#index"

  # Static pages
  get 'rules', to: 'pages#rules', as: :rules
  get 'safety', to: 'pages#safety', as: :safety
  get 'contacts', to: 'pages#contacts', as: :contacts

  get 'calendar', to: 'calendar#index', as: :calendar
  get 'tracks', to: 'tracks#index', as: :tracks
  get 'results', to: 'results#index', as: :results
  get 'wiki', to: 'wiki#index', as: :wiki

  # Admin panel (require_admin)
  get 'admin', to: 'admin#index', as: :admin
  get 'admin/events/new', to: 'admin#new_event', as: :new_admin_event
  post 'admin/events', to: 'admin#create_event', as: :admin_events
  get 'admin/events/:id/edit', to: 'admin#edit_event', as: :edit_admin_event
  patch 'admin/events/:id', to: 'admin#update_event', as: :admin_event_update
  delete 'admin/events/:id', to: 'admin#destroy_event', as: :admin_event_destroy
  patch 'admin/users/:id/role', to: 'admin#update_user_role', as: :admin_user_role
  patch 'admin/users/:id/block', to: 'admin#block_user', as: :admin_user_block
  patch 'admin/users/:id/unblock', to: 'admin#unblock_user', as: :admin_user_unblock
  patch 'admin/bookings/:id/confirm', to: 'admin#confirm_booking', as: :admin_booking_confirm
  patch 'admin/bookings/:id/cancel', to: 'admin#cancel_booking', as: :admin_booking_cancel
  post 'admin/timing/import', to: 'admin#import_laps', as: :admin_timing_import
  patch 'admin/timing/:id/finish', to: 'admin#finish_timing_session', as: :admin_timing_finish
  post 'admin/servers/poll', to: 'admin#poll_servers', as: :admin_servers_poll
  patch 'admin/servers/:id', to: 'admin#update_server', as: :admin_server_update
  get 'admin/media/videos/new', to: 'admin#new_video', as: :new_admin_video
  post 'admin/media/videos', to: 'admin#create_video', as: :admin_media_videos
  delete 'admin/media/videos/:id', to: 'admin#destroy_video', as: :admin_video_destroy
  get 'admin/media/news/new', to: 'admin#new_news', as: :new_admin_news
  post 'admin/media/news', to: 'admin#create_news', as: :admin_media_news
  delete 'admin/media/news/:id', to: 'admin#destroy_news', as: :admin_news_destroy

  # Live Timing & Telemetry
  get 'timing', to: 'timing#index', as: :timing
  get 'timing/:id', to: 'timing#show', as: :timing_session
  get 'timing/:id/live_feed', to: 'timing#live_feed'

  # Event registration (internal, Redmine #160)
  post 'events/:id/register', to: 'event_registrations#create', as: :event_register
  delete 'events/:id/register', to: 'event_registrations#destroy', as: :event_unregister

  # GPSDyno
  get 'power', to: 'gps_dyno#index', as: :power
  get 'power/new', to: 'gps_dyno#new', as: :new_gps_dyno
  post 'power', to: 'gps_dyno#create'
  get 'power/:id', to: 'gps_dyno#show', as: :gps_dyno_run

  # Championships & Series
  get 'championships', to: 'championships#index', as: :championships
  get 'championships/:slug', to: 'championships#show', as: :championship

  # Pilots & Teams
  get 'pilots', to: 'pilots#index', as: :pilots
  get 'pilots/:id', to: 'pilots#show', as: :pilot
  get 'teams', to: 'teams#index', as: :teams
  get 'teams/:slug', to: 'teams#show', as: :team

  # Garage & Car Logbooks
  get 'garage', to: 'garage#index', as: :garage
  get 'garage/feed', to: 'garage#feed', as: :garage_feed
  get 'garage/new', to: 'garage#new', as: :new_garage_car
  post 'garage', to: 'garage#create'
  get 'garage/:id', to: 'garage#show', as: :garage_car
  post 'garage/:id/logbook', to: 'garage#create_logbook_entry', as: :create_logbook_entry

  # Marketplace
  get 'market', to: 'market#index', as: :market
  get 'market/new', to: 'market#new', as: :new_market_listing
  post 'market', to: 'market#create'
  get 'market/:id', to: 'market#show', as: :market_listing
  get 'market/:id/edit', to: 'market#edit', as: :edit_market_listing
  patch 'market/:id', to: 'market#update', as: :market_listing_update
  delete 'market/:id', to: 'market#destroy', as: :market_listing_destroy
  patch 'market/:id/status', to: 'market#update_status', as: :market_listing_status

  # Simracing & AC Integration
  get 'virtual/servers', to: 'simracing#servers', as: :sim_servers
  get 'virtual/leaderboard', to: 'simracing#leaderboard', as: :sim_leaderboard
  get 'virtual/mods', to: 'simracing#mods', as: :sim_mods

  # Sim Club Booking
  get 'booking', to: 'booking#index', as: :booking
  post 'booking', to: 'booking#create'
  patch 'bookings/:id/cancel', to: 'booking#cancel', as: :booking_cancel

  # Auth & User Profile
  get 'login', to: 'sessions#new', as: :login
  post 'login', to: 'sessions#create'
  delete 'logout', to: 'sessions#destroy', as: :logout
  get 'register', to: 'users#new', as: :register
  post 'users', to: 'users#create'
  get 'profile', to: 'users#show', as: :profile
  get 'profile/edit', to: 'users#edit', as: :edit_profile
  patch 'profile', to: 'users#update', as: :profile_update
  get 'profile/password', to: 'users#edit_password', as: :edit_profile_password
  patch 'profile/password', to: 'users#update_password', as: :profile_password_update

  # Password recovery
  get 'password/new', to: 'password_resets#new', as: :new_password_reset
  post 'password', to: 'password_resets#create', as: :password_reset
  get 'password/:token/edit', to: 'password_resets#edit', as: :edit_password_reset
  patch 'password/:token', to: 'password_resets#update', as: :password_reset_update

  # Community Blogs & Articles
  get 'blogs', to: 'blogs#index', as: :blogs
  get 'blogs/new', to: 'blogs#new', as: :new_blog_post
  post 'blogs', to: 'blogs#create'
  get 'blogs/:slug', to: 'blogs#show', as: :blog_post
  get 'blogs/:slug/edit', to: 'blogs#edit', as: :edit_blog_post
  patch 'blogs/:slug', to: 'blogs#update', as: :blog_post_update
  delete 'blogs/:slug', to: 'blogs#destroy', as: :blog_post_destroy
  post 'blogs/:slug/comments', to: 'blogs#create_comment', as: :blog_post_comments
  post 'blogs/:slug/like', to: 'blogs#toggle_like', as: :blog_post_like
  patch 'comments/:id', to: 'blogs#update_comment', as: :article_comment_update
  delete 'comments/:id', to: 'blogs#destroy_comment', as: :article_comment_destroy

  # News & Media
  get 'news', to: 'media#news', as: :news
  get 'videos', to: 'media#videos', as: :videos

  # Global Omnisearch (Cmd+K)
  get 'search', to: 'search#index', as: :search

  # API routes for Wiki (AI service)
  get 'wiki/knowledge/:slug', to: 'wiki#knowledge', as: :wiki_knowledge, constraints: { slug: /(flags|preparation|trajectories)/ }
  post 'wiki/ask', to: 'wiki#ask'
end
