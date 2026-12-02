# Импорт протокола сессии тайминга из CSV.
# Формат строки (разделитель ; или ,):
#   pilot_name;car;lap_number;lap_time;sector_1;sector_2;sector_3;top_speed;is_valid
# lap_time/сектора — в секундах (например 101.25); is_valid: true/false/1/0.
# Повторный импорт идемпотентен: круг с той же (сессия, пилот, номер круга) не дублируется.
class TimingProtocolImporter
  Result = Struct.new(:imported, :skipped, :created_pilots, keyword_init: true)

  def self.import(timing_session, content)
    new(timing_session).import(content)
  end

  def initialize(timing_session)
    @session = timing_session
  end

  def import(content)
    imported = 0
    skipped = 0
    created_pilots = 0

    content.strip.split(/\r?\n/).each_with_index do |line, idx|
      parts = line.split(/[;,\t]/).map(&:strip)
      next if parts.compact.empty?
      next if header?(parts, content, idx)

      pilot_name, car, lap_number, lap_time, s1, s2, s3, top_speed, valid = parse_row(parts)
      if pilot_name.blank? || lap_time.blank? || lap_time.to_f <= 0
        skipped += 1
        next
      end

      pilot = Pilot.find_by("lower(name) = ?", pilot_name.downcase)
      if pilot.nil?
        pilot = Pilot.create!(name: pilot_name, car: car.presence || "Гоночный автомобиль")
        created_pilots += 1
      end

      lap_attrs = {
        pilot: pilot,
        lap_number: lap_number,
        lap_time: lap_time.to_f,
        sector_1_time: s1.present? ? s1.to_f : nil,
        sector_2_time: s2.present? ? s2.to_f : nil,
        sector_3_time: s3.present? ? s3.to_f : nil,
        top_speed: top_speed.present? ? top_speed.to_f : nil,
        is_valid: to_bool(valid, default: true)
      }

      if duplicate?(pilot, lap_number, lap_attrs)
        skipped += 1
        next
      end

      @session.lap_results.create!(lap_attrs)
      imported += 1
    end

    Result.new(imported: imported, skipped: skipped, created_pilots: created_pilots)
  end

  private

  def header?(parts, content, idx)
    # строка-заголовок: в ней нет числового времени круга
    lap_time = parts[3]
    idx.zero? && content.match?(/pilot/i) && (lap_time.nil? || lap_time.to_f.zero?)
  end

  def parse_row(parts)
    [
      parts[0], # pilot_name
      parts[1], # car
      parts[2].present? ? parts[2].to_i : nil, # lap_number
      parts[3], # lap_time
      parts[4], # sector_1
      parts[5], # sector_2
      parts[6], # sector_3
      parts[7], # top_speed
      parts[8]  # is_valid
    ]
  end

  def duplicate?(pilot, lap_number, lap_attrs)
    return false if lap_number.blank?
    @session.lap_results.exists?(pilot: pilot, lap_number: lap_number)
  end

  def to_bool(value, default:)
    return default if value.blank?
    %w[true 1 да yes].include?(value.to_s.strip.downcase)
  end
end
