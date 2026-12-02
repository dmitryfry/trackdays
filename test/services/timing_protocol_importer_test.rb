require "test_helper"

class TimingProtocolImporterTest < ActiveSupport::TestCase
  setup do
    @session = TimingSession.create!(
      track: tracks(:one),
      name: "Сессия для импорта",
      session_type: "track_day",
      started_at: Time.current,
      status: "finished"
    )
    @csv = <<~CSV
      pilot_name;car;lap_number;lap_time;sector_1;sector_2;sector_3;top_speed;is_valid
      Сергей Борисов;BMW M2 CS Racing;1;101.250;32.1;35.2;33.95;215.4;true
      Сергей Борисов;BMW M2 CS Racing;2;100.980;31.9;35.0;33.8;216.0;true
      Новый Пилот;Toyota GR Yaris;1;108.400;33.5;36.1;34.7;198.2;false
      ;Без имени;3;99.0;;;;;
      Пилот Без Времени;Some Car;4;;;;;;
      Сергей Борисов;BMW M2 CS Racing;1;101.250;;;;;;true
    CSV
  end

  test "imports laps, creates missing pilots and skips bad rows" do
    result = TimingProtocolImporter.import(@session, @csv)

    assert_equal 3, result.imported, "валидные круги импортированы"
    assert_equal 3, result.skipped, "строки без имени/времени и дубликат пропущены"
    assert_equal 2, result.created_pilots, "Борисов и Новый Пилот создаются в пустой базе"

    laps = @session.lap_results.order(lap_time: :asc)
    assert_equal 3, laps.count
    assert_equal 100.98, laps.first.lap_time.to_f

    borisov = Pilot.find_by("lower(name) = ?", "Сергей Борисов".downcase)
    assert_not_nil borisov
    assert_equal "BMW M2 CS Racing", borisov.car

    invalid = @session.lap_results.find_by(is_valid: false)
    assert_not_nil invalid, "флаг is_valid из протокола учитывается"
    assert_equal "Новый Пилот", invalid.pilot.name
  end

  test "re-import does not duplicate laps" do
    TimingProtocolImporter.import(@session, @csv)
    result = TimingProtocolImporter.import(@session, @csv)
    assert_equal 0, result.imported
    assert_equal 6, result.skipped
    assert_equal 3, @session.lap_results.count
  end
end
