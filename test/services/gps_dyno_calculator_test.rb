require "test_helper"

class GpsDynoCalculatorTest < ActiveSupport::TestCase
  test "two column time and speed log is accepted" do
    csv = File.read(Rails.root.join("test/fixtures/files/gps_dyno_log.csv"))
    points = GpsDynoCalculator.parse_csv(csv)
    assert_operator points.size, :>=, 2
    assert_equal 1.0, points.first[:time_s]
    assert_equal 100, points.first[:speed_kmh]
  end

  test "headerless two column log is accepted" do
    points = GpsDynoCalculator.parse_csv("0,30\n1,40\n2,55\n")
    assert_equal 3, points.size
    assert_equal 55, points.last[:speed_kmh]
  end

  test "named dragy columns are used instead of the first numbers" do
    csv = "distance,time,speed\n10,1.2,80\n20,2.4,110\n"
    points = GpsDynoCalculator.parse_csv(csv)
    assert_equal [{ time_s: 1.2, speed_kmh: 80 }, { time_s: 2.4, speed_kmh: 110 }], points
  end

  test "latitude longitude speed file is rejected" do
    csv = "latitude,longitude,speed\n55.75,37.62,80\n55.76,37.63,95\n"
    assert_equal [], GpsDynoCalculator.parse_csv(csv)
  end
end
