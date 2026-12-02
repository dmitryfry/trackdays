require "test_helper"

class SeedsTest < ActiveSupport::TestCase
  test "seeds populate every section on a fresh run" do
    load Rails.root.join("db/seeds.rb")

    assert User.where(role: "admin").exists?, "admin user должен быть создан"
    assert_operator Article.count, :>=, 5, "статьи должны быть засеяны"
    assert_operator Comment.count, :>=, 5, "комментарии должны быть засеяны"
    assert_operator MediaVideo.count, :>=, 5, "видео должны быть засеяны"
    assert_operator SimServer.count, :>=, 3, "AC-серверы должны быть засеяны"
    assert_operator SimLapRecord.count, :>=, 5, "рекорды должны быть засеяны"
    assert_operator SimMod.count, :>=, 5, "моды должны быть засеяны"
    assert_operator SimulatorSlot.count, :>=, 3, "симуляторы должны быть засеяны"
    assert_operator GarageCar.count, :>=, 6, "машины гаража должны быть засеяны"
    assert_operator LogbookEntry.count, :>=, 5, "бортжурналы должны быть засеяны"
    assert_operator MarketListing.count, :>=, 4, "объявления должны быть засеяны"
  end

  test "re-running seeds does not duplicate records" do
    load Rails.root.join("db/seeds.rb")
    counts_after_first_run = section_counts

    load Rails.root.join("db/seeds.rb")

    assert_equal counts_after_first_run, section_counts,
                 "повторный запуск сидов не должен создавать дубликаты"
  end

  private

  def section_counts
    {
      users: User.count,
      articles: Article.count,
      comments: Comment.count,
      media_videos: MediaVideo.count,
      sim_servers: SimServer.count,
      sim_lap_records: SimLapRecord.count,
      sim_mods: SimMod.count,
      simulator_slots: SimulatorSlot.count,
      garage_cars: GarageCar.count,
      logbook_entries: LogbookEntry.count,
      market_listings: MarketListing.count,
      tracks: Track.count,
      teams: Team.count,
      pilots: Pilot.count,
      championships: Championship.count,
      championship_stages: ChampionshipStage.count,
      championship_standings: ChampionshipStanding.count,
      timing_sessions: TimingSession.count,
      lap_results: LapResult.count,
      gps_dyno_runs: GpsDynoRun.count,
      market_categories: MarketCategory.count
    }
  end
end
