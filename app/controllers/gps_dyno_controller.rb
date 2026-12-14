class GpsDynoController < ApplicationController
  before_action :require_user, only: [:new, :create]

  def index
    if params[:demo] == "1"
      @runs = GpsDynoRun.includes(:pilot).demo.top_power.limit(20)
      @showing_demo = true
    else
      @runs = GpsDynoRun.includes(:pilot).real.top_power.limit(20)
    end
  end

  def show
    @run = GpsDynoRun.includes(:pilot, :garage_car).find(params[:id])
  end

  def new
    @run = GpsDynoRun.new(car_mass_kg: 1450)
    @garage_cars = current_user_pilot_cars
  end

  def create
    mass = params[:car_mass_kg].to_f
    mass = 1450.0 if mass <= 0

    points = []
    if params[:log_file].present?
      content = params[:log_file].read
      points = GpsDynoCalculator.parse_csv(content)
      filename = params[:log_file].original_filename
      if points.size < 2
        @run = GpsDynoRun.new
        @run.errors.add(:base, "Файл не похож на лог time/speed Dragy или RaceChrono")
        @garage_cars = current_user_pilot_cars
        render :new, status: :unprocessable_entity
        return
      end
    end

    # Симулированный 100-200 замер без CSV — помечаем как демо
    is_demo = points.empty?
    if is_demo
      t_start = 0.0
      (100..200).step(5).each_with_index do |spd, idx|
        # Simulated sports car pull ~8-9s from 100 to 200
        dt = 0.4 + (spd - 100) * 0.005
        t_start += dt
        points << { time_s: t_start.round(2), speed_kmh: spd.to_f }
      end
      filename = "Manual/Simulated Pull"
    end

    calc = GpsDynoCalculator.calculate(mass_kg: mass, points: points)

    @run = GpsDynoRun.new(
      title: params[:title].presence || "#{params[:car_model]} Dyno Run",
      car_model: params[:car_model].presence || "Гоночный автомобиль",
      car_mass_kg: mass,
      calculated_hp: calc[:hp],
      calculated_torque_nm: calc[:torque_nm],
      standard: "SAE J1349",
      run_date: Date.current,
      chart_data: calc[:chart],
      source_file_name: filename,
      pilot: current_user.ensure_pilot!,
      garage_car: owned_garage_car(params[:garage_car_id]),
      is_demo: is_demo
    )

    if @run.save
      redirect_to gps_dyno_run_path(@run), notice: "Замер мощности успешно рассчитан!"
    else
      @garage_cars = current_user_pilot_cars
      render :new, status: :unprocessable_entity
    end
  end

  private

  # Машины гаража, привязанные к пилоту текущего пользователя
  def current_user_pilot_cars
    @current_user_pilot_cars ||= current_user.ensure_pilot!.garage_cars
  end

  def owned_garage_car(garage_car_id)
    return nil if garage_car_id.blank?
    current_user_pilot_cars.find_by(id: garage_car_id)
  end
end
