require "test_helper"

class ChampionshipsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @championship = Championship.create!(
      name: "Тестовый Чемпионат",
      slug: "test-cup",
      category: "circuit"
    )
    @season = ChampionshipSeason.create!(
      championship: @championship,
      year: 2026,
      title: "Сезон 2026"
    )
  end

  test "should get index" do
    get championships_url
    assert_response :success
    assert_includes response.body, "Тестовый Чемпионат"
  end

  test "should show championship" do
    get championship_url(@championship.slug)
    assert_response :success
    assert_includes response.body, "Тестовый Чемпионат"
    assert_includes response.body, "Сезон 2026"
  end

  test "a past stage is not labelled upcoming" do
    track = Track.create!(name: "Игора Драйв")
    ChampionshipStage.create!(
      championship_season: @season,
      track: track,
      stage_number: 4,
      title: "Кубок Игора Драйв",
      date: Date.new(2026, 8, 30),
      status: "upcoming"
    )
    ChampionshipStage.create!(
      championship_season: @season,
      track: track,
      stage_number: 5,
      title: "Зимний этап",
      date: Date.new(2027, 2, 1),
      status: "upcoming"
    )
    team = Team.create!(name: "Лукойл Рейсинг", slug: "lukoil-test")
    pilot = Pilot.create!(name: "Кирилл Ладыгин", car: "Audi", team: team)
    ChampionshipStanding.create!(
      championship_season: @season,
      pilot: pilot,
      team: team,
      racing_class: "TCR",
      position: 1,
      points: 145
    )

    get championship_url(@championship.slug)
    assert_response :success
    assert_select "div", text: /Кубок Игора Драйв/ do
      assert_select "span", text: "Завершен"
    end
    assert_select "div", text: /Зимний этап/ do
      assert_select "span", text: "Предстоящий"
    end
    assert_includes response.body, "145"
    assert_select "a[href=?]", team_path(team.slug), text: "Лукойл Рейсинг"
  end
end
