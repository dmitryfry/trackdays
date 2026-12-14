# frozen_string_literal: true

class GpsDynoCalculator
  # Standard air density at sea level, 20°C (kg/m^3)
  AIR_DENSITY = 1.2041
  GRAVITY = 9.80665

  def self.calculate(mass_kg:, points:, frontal_area_m2: 2.1, drag_coefficient: 0.33, rolling_resistance_coeff: 0.015)
    # points: array of { time_s: Float, speed_kmh: Float }
    sorted_points = points.sort_by { |p| p[:time_s] }
    return { hp: 0, torque_nm: 0, chart: [] } if sorted_points.size < 2

    chart = []
    max_power_watts = 0.0

    (1...sorted_points.size).each do |i|
      p0 = sorted_points[i - 1]
      p1 = sorted_points[i]

      dt = p1[:time_s] - p0[:time_s]
      next if dt <= 0.001

      v0 = p0[:speed_kmh] / 3.6 # m/s
      v1 = p1[:speed_kmh] / 3.6 # m/s
      v_avg = (v0 + v1) / 2.0

      acceleration = (v1 - v0) / dt # m/s^2
      next if acceleration < 0 # ignore deceleration

      # Inertial mass including ~8% drivetrain rotational inertia
      effective_mass = mass_kg * 1.08
      f_accel = effective_mass * acceleration
      f_aero = 0.5 * AIR_DENSITY * drag_coefficient * frontal_area_m2 * (v_avg**2)
      f_roll = mass_kg * GRAVITY * rolling_resistance_coeff

      total_force = f_accel + f_aero + f_roll
      power_watts = total_force * v_avg

      # Engine power assuming ~15% drivetrain loss
      crank_power_watts = power_watts / 0.85
      crank_hp = (crank_power_watts / 735.49875).round # Metric HP

      max_power_watts = [max_power_watts, crank_power_watts].max

      chart << {
        time_s: p1[:time_s].round(2),
        speed_kmh: p1[:speed_kmh].round(1),
        hp: crank_hp
      }
    end

    max_hp = (max_power_watts / 735.49875).round
    # Estimated peak torque in Nm (typical turbo/sport ratio ~1.3-1.4x of HP)
    max_torque = (max_hp * 1.35).round

    {
      hp: max_hp,
      torque_nm: max_torque,
      chart: chart
    }
  end

  TIME_HEADERS = ["time", "time s", "elapsed", "elapsed time", "timestamp", "время", "t"].freeze
  SPEED_HEADERS = ["speed", "speed kmh", "gps speed", "velocity", "км/ч", "km/h", "скорость"].freeze

  # Только явные колонки time/speed (Dragy, RaceChrono) или ровно два числовых столбца.
  # Широкий файл с широтой и долготой не становится кривой разгона.
  def self.parse_csv(content)
    rows = content.to_s.strip.split(/\r?\n/).reject(&:blank?).map { |line| line.split(/[;,\t]/).map(&:strip) }
    return [] if rows.empty?

    time_idx, speed_idx = header_indexes(rows.first)
    data = if time_idx && speed_idx
      rows.drop(1)
    elsif two_numeric_columns?(rows)
      time_idx, speed_idx = 0, 1
      rows
    else
      return []
    end

    points = []
    data.each do |parts|
      time = numeric_cell(parts[time_idx])
      speed = numeric_cell(parts[speed_idx])
      next if time.nil? || speed.nil? || time.negative? || speed.negative?
      points << { time_s: time, speed_kmh: speed }
    end
    points
  end

  def self.header_indexes(header)
    names = header.map { |cell| normalize_header(cell) }
    time_idx = names.index { |name| TIME_HEADERS.include?(name) }
    speed_idx = names.index { |name| SPEED_HEADERS.include?(name) }
    return [nil, nil] unless time_idx && speed_idx && time_idx != speed_idx
    [time_idx, speed_idx]
  end

  def self.normalize_header(cell)
    cell.to_s.downcase.gsub(/\(.*?\)/, "").tr("_", " ").gsub(/\s+/, " ").strip
  end

  def self.two_numeric_columns?(rows)
    rows.all? { |row| row.size == 2 && numeric_cell(row[0]) && numeric_cell(row[1]) }
  end

  def self.numeric_cell(value)
    return nil if value.blank?
    text = value.to_s.strip.tr(",", ".")
    return nil unless text.match?(/\A-?\d+(\.\d+)?\z/)
    text.to_f
  end
  private_class_method :header_indexes, :normalize_header, :two_numeric_columns?, :numeric_cell
end
