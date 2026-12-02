# Idempotent seed data for TrackDays.
# Safe to re-run: every record is looked up by a stable unique key
# (name / slug / email / title) before being created.
# Demo accounts use the password "trackdays2026" — change it in real deployments.

# 1. Tracks
moscow_raceway = Track.find_by(name: 'Moscow Raceway') || Track.create!(
  name: 'Moscow Raceway',
  location: 'Московская обл., Волоколамский р-н',
  length_km: 4.07,
  turns: 15,
  difficulty: 'Профи',
  image_url: 'https://picsum.photos/800/400?random=1',
  description: 'Трасса высшей категории FIA Grade 1. Техничная, с перепадом высот.',
  source_key: 'mrv',
  official_url: 'https://moscowraceway.ru/'
)

igora_drive = Track.find_by(name: 'Igora Drive') || Track.create!(
  name: 'Igora Drive',
  location: 'Ленинградская обл., Приозерское ш.',
  length_km: 5.18,
  turns: 20,
  difficulty: 'Профи',
  image_url: 'https://picsum.photos/800/400?random=2',
  description: 'Самый современный автодром в России. Быстрые секции и сложные шпильки.',
  source_key: 'igora',
  official_url: 'https://drive-igora.ru/'
)

adm_raceway = Track.find_by(name: 'ADM Raceway') || Track.create!(
  name: 'ADM Raceway',
  location: 'Московская обл., Мячково',
  length_km: 3.27,
  turns: 16,
  difficulty: 'Любитель',
  image_url: 'https://picsum.photos/800/400?random=3',
  description: 'Колыбель российского кольца и дрифта.'
)

nring = Track.find_by(name: 'NRing') || Track.create!(
  name: 'NRing',
  location: 'Нижний Новгород',
  length_km: 3.22,
  turns: 12,
  difficulty: 'Любитель',
  image_url: 'https://picsum.photos/800/400?random=4',
  description: 'Плоская, но очень быстрая трасса с интересными связками.',
  source_key: 'nring',
  official_url: 'https://nring.ru/'
)

smolensk_ring = Track.find_by(name: 'Смоленское кольцо') || Track.create!(
  name: 'Смоленское кольцо',
  location: 'Смоленская обл., Дорогобужский р-н',
  length_km: 3.36,
  turns: 13,
  difficulty: 'Любитель',
  image_url: 'https://picsum.photos/800/400?random=5',
  description: 'Международный автодром под Смоленском. Принимает этапы РСКГ.',
  source_key: 'smolensk',
  official_url: 'https://smolenskring.ru/'
)

kazan_canyon = Track.find_by(name: 'KazanRing Canyon') || Track.create!(
  name: 'KazanRing Canyon',
  location: 'Республика Татарстан, Казань',
  length_km: 3.48,
  turns: 14,
  difficulty: 'Любитель',
  image_url: 'https://picsum.photos/800/400?random=6',
  description: 'Горный автодром с перепадом высот.',
  source_key: 'kazan',
  official_url: 'https://kznring.ru/'
)

# 2. Teams
lukoil_racing = Team.find_by(slug: 'lukoil-racing') || Team.create!(
  name: 'LUKOIL Racing Team',
  slug: 'lukoil-racing',
  city: 'Москва',
  description: 'Старейшая и одна из наиболее титулованных профессиональных гоночных команд России.',
  points: 420
)

carville_racing = Team.find_by(slug: 'carville-racing') || Team.create!(
  name: 'Carville Racing',
  slug: 'carville-racing',
  city: 'Санкт-Петербург',
  description: 'Заводская гоночная команда производителей автокомпонентов Luzar, Airline, Trialli.',
  points: 385
)

apex_motorsport = Team.find_by(slug: 'apex-motorsport') || Team.create!(
  name: 'Apex Club Motorsport',
  slug: 'apex-motorsport',
  city: 'Москва',
  description: 'Клубная команда энтузиастов Time Attack и длинных гонок.',
  points: 290
)

# 3. Pilots
pilot1 = Pilot.find_by(name: 'Алексей Дудукало') || Pilot.create!(
  team: lukoil_racing,
  name: 'Алексей Дудукало',
  car: 'Audi RS3 LMS TCR',
  pilot_class: 'TCR',
  best_lap: '1:39.812',
  hometown: 'Москва',
  racing_number: 7,
  starts_count: 84,
  wins_count: 32,
  podiums_count: 51,
  points: 215,
  bio: 'Многократный чемпион России по кольцевым гонкам, мастер спорта международного класса.'
)

pilot2 = Pilot.find_by(name: 'Григорий Бурлуцкий') || Pilot.create!(
  team: carville_racing,
  name: 'Григорий Бурлуцкий',
  car: 'Hyundai i30 N TCR',
  pilot_class: 'TCR',
  best_lap: '1:40.104',
  hometown: 'Санкт-Петербург',
  racing_number: 19,
  starts_count: 62,
  wins_count: 14,
  podiums_count: 28,
  points: 170,
  bio: 'Победитель этапов СМП РСКГ Туринг, регулярный призер кубковых гонок.'
)

pilot3 = Pilot.find_by(name: 'Алексей Петров') || Pilot.create!(
  team: apex_motorsport,
  name: 'Алексей Петров',
  car: 'Subaru WRX STI Spec-C',
  pilot_class: 'Time Attack Pro',
  best_lap: '1:44.320',
  hometown: 'Москва',
  racing_number: 44,
  starts_count: 28,
  wins_count: 6,
  podiums_count: 12,
  points: 110,
  bio: 'Пилот Time Attack чемпионатов LTAC и Turbo-Pro, активный участник открытых трек-дней.'
)

pilot4 = Pilot.find_by(name: 'Михаил Степанов') || Pilot.create!(
  team: apex_motorsport,
  name: 'Михаил Степанов',
  car: 'Porsche 911 GT3 (992)',
  pilot_class: 'Supercar',
  best_lap: '1:41.250',
  hometown: 'Казань',
  racing_number: 88,
  starts_count: 35,
  wins_count: 9,
  podiums_count: 18,
  points: 145,
  bio: 'Регулярный участник REC и GT Cup Open.'
)

# 4. Users (demo accounts, password "trackdays2026")
admin_user = User.find_by(email: 'admin@trackdays.ru') || User.create!(
  name: 'Дмитрий Организатор',
  email: 'admin@trackdays.ru',
  password: 'trackdays2026',
  role: 'admin',
  telegram_username: 'trackdays_admin',
  bio: 'Администратор платформы TrackDays.'
)

organizer_user = User.find_by(email: 'organizer@trackdays.ru') || User.create!(
  name: 'Игорь Захарченко',
  email: 'organizer@trackdays.ru',
  password: 'trackdays2026',
  role: 'organizer',
  telegram_username: 'zakhar_td',
  bio: 'Организатор клубных трек-дней на Moscow Raceway и Игора Драйв.'
)

pilot_user = User.find_by(email: 'petrov@trackdays.ru') || User.create!(
  name: 'Алексей Петров',
  email: 'petrov@trackdays.ru',
  password: 'trackdays2026',
  role: 'pilot',
  pilot: pilot3,
  telegram_username: 'petrov_timeattack',
  bio: 'Пилот Apex Club Motorsport, Time Attack Pro.'
)

# 5. Championships & Seasons
rskg = Championship.find_by(slug: 'rskg-touring') || Championship.create!(
  name: 'СМП РСКГ Туринг',
  slug: 'rskg-touring',
  category: 'Кольцевые гонки',
  description: 'Главный чемпионат страны по автомобильным кольцевым гонкам в классах TCR, Супер-Продакшн и Туринг-Лайт.',
  rules_url: 'https://raf-rcrs.ru/documents/'
)

rec = Championship.find_by(slug: 'rec-endurance') || Championship.create!(
  name: 'REC (Russian Endurance Challenge)',
  slug: 'rec-endurance',
  category: 'Гонки на выносливость',
  description: 'Серия 4-часовых гонок на выносливость на главных автодромах страны.',
  rules_url: 'https://rusendurance.com/'
)

ltac = Championship.find_by(slug: 'ltac-time-attack') || Championship.create!(
  name: 'LTAC (Lap Time Attack Cup)',
  slug: 'ltac-time-attack',
  category: 'Time Attack',
  description: 'Крупнейший любительский и полупрофессиональный кубок на лучшее время круга.',
  rules_url: 'https://ltac.ru/'
)

season_rskg = ChampionshipSeason.find_by(championship: rskg, year: 2026) || ChampionshipSeason.create!(
  championship: rskg,
  year: 2026,
  title: 'Сезон 2026'
)

[
  { track: moscow_raceway, stage_number: 1, date: Date.parse('2026-05-18'), title: 'Гран-При Москвы', status: 'completed' },
  { track: smolensk_ring, stage_number: 2, date: Date.parse('2026-06-20'), title: 'Смоленский этап', status: 'completed' },
  { track: kazan_canyon, stage_number: 3, date: Date.parse('2026-07-25'), title: 'Казанский каньон', status: 'completed' },
  { track: igora_drive, stage_number: 4, date: Date.parse('2026-08-30'), title: 'Кубок Игора Драйв', status: 'upcoming' },
  { track: nring, stage_number: 5, date: Date.parse('2026-09-20'), title: 'Нижегородское кольцо', status: 'upcoming' }
].each do |attrs|
  ChampionshipStage.find_by(championship_season: season_rskg, stage_number: attrs[:stage_number]) ||
    ChampionshipStage.create!({ championship_season: season_rskg }.merge(attrs))
end

[
  { pilot: pilot1, team: lukoil_racing, racing_class: 'TCR', position: 1, points: 145.0 },
  { pilot: pilot2, team: carville_racing, racing_class: 'TCR', position: 2, points: 122.0 },
  { pilot: pilot4, team: apex_motorsport, racing_class: 'TCR', position: 3, points: 98.0 }
].each do |attrs|
  ChampionshipStanding.find_by(championship_season: season_rskg, pilot: attrs[:pilot]) ||
    ChampionshipStanding.create!({ championship_season: season_rskg }.merge(attrs))
end

# 6. Timing Sessions & Telemetry
timing_session_live = TimingSession.find_by(name: 'Трек-день: Быстрая группа (Сессия 4)') || TimingSession.create!(
  track: moscow_raceway,
  name: 'Трек-день: Быстрая группа (Сессия 4)',
  session_type: 'track_day',
  started_at: Time.current - 20.minutes,
  status: 'live',
  weather_temp: '+23°C',
  track_temp: '+31°C',
  condition: 'Сухо'
)

[
  { pilot: pilot1, lap_number: 5, lap_time: 99.812, is_valid: true, sector_1_time: 29.120, sector_2_time: 38.250, sector_3_time: 32.442, top_speed: 236.4, gap: 'ЛИДЕР' },
  { pilot: pilot2, lap_number: 6, lap_time: 100.104, is_valid: true, sector_1_time: 29.280, sector_2_time: 38.310, sector_3_time: 32.514, top_speed: 234.1, gap: '+0.292' },
  { pilot: pilot4, lap_number: 4, lap_time: 101.250, is_valid: true, sector_1_time: 29.410, sector_2_time: 38.890, sector_3_time: 32.950, top_speed: 242.8, gap: '+1.438' },
  { pilot: pilot3, lap_number: 7, lap_time: 104.320, is_valid: true, sector_1_time: 30.150, sector_2_time: 40.120, sector_3_time: 34.050, top_speed: 221.5, gap: '+4.508' }
].each do |attrs|
  LapResult.find_by(timing_session: timing_session_live, pilot: attrs[:pilot], lap_number: attrs[:lap_number]) ||
    LapResult.create!({ timing_session: timing_session_live }.merge(attrs))
end

# Past session archive
timing_session_past = TimingSession.find_by(name: 'Кубок Санкт-Петербурга Квалификация') || TimingSession.create!(
  track: igora_drive,
  name: 'Кубок Санкт-Петербурга Квалификация',
  session_type: 'qualifying',
  started_at: 2.days.ago,
  status: 'finished',
  weather_temp: '+19°C',
  track_temp: '+25°C',
  condition: 'Сухо'
)

[
  { pilot: pilot1, lap_number: 4, lap_time: 122.410, is_valid: true, sector_1_time: 38.2, sector_2_time: 45.1, sector_3_time: 39.11, top_speed: 229.0, gap: 'ЛИДЕР' },
  { pilot: pilot2, lap_number: 5, lap_time: 123.150, is_valid: true, sector_1_time: 38.5, sector_2_time: 45.4, sector_3_time: 39.25, top_speed: 226.5, gap: '+0.740' }
].each do |attrs|
  LapResult.find_by(timing_session: timing_session_past, pilot: attrs[:pilot], lap_number: attrs[:lap_number]) ||
    LapResult.create!({ timing_session: timing_session_past }.merge(attrs))
end

# 7. GPSDyno Runs
sample_chart = (100..210).step(10).map.with_index do |spd, idx|
  { "time_s" => (idx * 0.7 + 1.0).round(2), "speed_kmh" => spd, "hp" => (310 + idx * 8 - (idx > 7 ? idx * 5 : 0)) }
end

[
  {
    pilot: pilot4,
    title: 'Porsche 911 GT3 (992) Akrapovic Exhaust',
    car_model: 'Porsche 911 GT3',
    car_mass_kg: 1490,
    calculated_hp: 512,
    calculated_torque_nm: 485,
    standard: 'SAE J1349',
    run_date: Date.parse('2026-06-12'),
    chart_data: sample_chart,
    source_file_name: 'Dragy_992GT3_100-200.csv'
  },
  {
    pilot: pilot1,
    title: 'Audi RS3 TCR 2.0 TFSI BoP Setup',
    car_model: 'Audi RS3 LMS',
    car_mass_kg: 1265,
    calculated_hp: 354,
    calculated_torque_nm: 430,
    standard: 'SAE J1349',
    run_date: Date.parse('2026-05-10'),
    chart_data: sample_chart,
    source_file_name: 'RaceChrono_RS3_MRW.csv'
  },
  {
    pilot: pilot3,
    title: 'Subaru Impreza WRX STI Spec-C VF37 Twinscroll',
    car_model: 'Subaru WRX STI',
    car_mass_kg: 1410,
    calculated_hp: 368,
    calculated_torque_nm: 495,
    standard: 'SAE J1349',
    run_date: Date.parse('2026-07-01'),
    chart_data: sample_chart,
    source_file_name: 'Dragy_STI_Pull4th.csv'
  }
].each do |attrs|
  GpsDynoRun.find_by(title: attrs[:title]) || GpsDynoRun.create!(attrs)
end

# 8. Garage cars & logbooks
subaru_sti = GarageCar.find_by(make: 'Subaru', model: 'Impreza WRX STI Spec-C') || GarageCar.create!(
  pilot: pilot3,
  make: 'Subaru',
  model: 'Impreza WRX STI Spec-C',
  year: 2018,
  car_class: 'Time Attack',
  mass_kg: 1410.0,
  power_hp: 368,
  drivetrain: 'AWD',
  specs: 'Турбина VF37 Twinscroll, интеркулер Garrett, тормоза AP Racing Pro 5000+, слики Nankang AR-1.',
  image_url: 'https://images.unsplash.com/photo-1568605117036-5fe5e7bab0b7?auto=format&fit=crop&w=1200&q=80',
  for_rent: false,
  car_of_the_week: true
)

porsche_gt3 = GarageCar.find_by(make: 'Porsche', model: '911 GT3 (992)') || GarageCar.create!(
  pilot: pilot4,
  make: 'Porsche',
  model: '911 GT3 (992)',
  year: 2023,
  car_class: 'Supercar',
  mass_kg: 1490.0,
  power_hp: 512,
  drivetrain: 'RWD',
  specs: 'Заводской Clubsport пакет: каркас FIA, ковши Recaro, ремни Schroth, пожаротушение.',
  image_url: 'https://images.unsplash.com/photo-1614162692292-7ac56d7f7f1e?auto=format&fit=crop&w=1200&q=80',
  for_rent: true
)

audi_rs3 = GarageCar.find_by(make: 'Audi', model: 'RS3 LMS TCR') || GarageCar.create!(
  pilot: pilot1,
  make: 'Audi',
  model: 'RS3 LMS TCR',
  year: 2021,
  car_class: 'Race',
  mass_kg: 1265.0,
  power_hp: 354,
  drivetrain: 'FWD',
  specs: 'Боевой комплект Yokohama, телеметрия MoTeC, подвеска KW Competition.',
  image_url: 'https://images.unsplash.com/photo-1541348263662-e0c8de4259ba?auto=format&fit=crop&w=1200&q=80',
  for_rent: true
)

hyundai_i30 = GarageCar.find_by(make: 'Hyundai', model: 'i30 N TCR') || GarageCar.create!(
  pilot: pilot2,
  make: 'Hyundai',
  model: 'i30 N TCR',
  year: 2022,
  car_class: 'Race',
  mass_kg: 1280.0,
  power_hp: 350,
  drivetrain: 'FWD',
  specs: 'Секвентальная КПП, каркас FIA, полностью обслужена после сезона.',
  image_url: 'https://images.unsplash.com/photo-1568844293986-8d0400bd5e0b?auto=format&fit=crop&w=1200&q=80',
  for_rent: false
)

bmw_m2 = GarageCar.find_by(make: 'BMW', model: 'M2 CS Racing') || GarageCar.create!(
  pilot: pilot3,
  make: 'BMW',
  model: 'M2 CS Racing',
  year: 2020,
  car_class: 'Track',
  mass_kg: 1520.0,
  power_hp: 450,
  drivetrain: 'RWD',
  specs: 'Клубный BMW M Motorsport: гоночная подвеска, дифференциал M Diff, ковш, каркас.',
  image_url: 'https://images.unsplash.com/photo-1555215695-3004980ad54e?auto=format&fit=crop&w=1200&q=80',
  for_rent: false
)

mazda_mx5 = GarageCar.find_by(make: 'Mazda', model: 'MX-5 Cup ND') || GarageCar.create!(
  pilot: pilot4,
  make: 'Mazda',
  model: 'MX-5 Cup ND',
  year: 2019,
  car_class: 'Track',
  mass_kg: 1080.0,
  power_hp: 190,
  drivetrain: 'RWD',
  specs: 'Готовый к гонкам кубковый MX-5: каркас, ковш, секвенталь, слики.',
  image_url: 'https://images.unsplash.com/photo-1595787572011-b6f66eb76308?auto=format&fit=crop&w=1200&q=80',
  for_rent: true
)

clio_cup = GarageCar.find_by(make: 'Renault', model: 'Clio Cup V') || GarageCar.create!(
  pilot: pilot2,
  make: 'Renault',
  model: 'Clio Cup V',
  year: 2021,
  car_class: 'Track',
  mass_kg: 1130.0,
  power_hp: 220,
  drivetrain: 'FWD',
  specs: 'Кубковый Clio Cup: турбированный 1.3, секвенталь Sadev, каркас FIA.',
  image_url: 'https://images.unsplash.com/photo-1580273916550-e323be2ae537?auto=format&fit=crop&w=1200&q=80',
  for_rent: false
)

[
  {
    garage_car: subaru_sti,
    title: 'Первые сессии на новом компаунде Nankang AR-1',
    content: 'Обкатал новый комплект AR-1 на Игора Драйв. За три сессии прогрессия хваткого края — после десятого круга слики вышли в окно. Личник 1:45.1, до целевых 1:44.3 остаётся доработать вход в первую шпильку.',
    date: Date.parse('2026-08-30'),
    onboard_video_url: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ'
  },
  {
    garage_car: subaru_sti,
    title: 'Замер разгона для GPSDyno',
    content: 'Снял четыре прогона 100–200 на прямом участке. Лучший — 11.4 с, данные ушли в GPSDyno для расчёта мощности.',
    date: Date.parse('2026-07-01')
  },
  {
    garage_car: porsche_gt3,
    title: 'Трек-день на Moscow Raceway: работает Clubsport',
    content: 'Двенадцать сессий без единой проблемы. Тормоза Endless износились на 30%, колодки хватит ещё на два трек-дня. Аэродинамика на прямой стабилизирует машину заметно лучше прошлого пакета.',
    date: Date.parse('2026-06-12'),
    onboard_video_url: 'https://vkvideo.ru/video-12345678_456239017'
  },
  {
    garage_car: audi_rs3,
    title: 'Подготовка к этапу РСКГ: сервис и настройка',
    content: 'Полное обслуживание после этапа: сцепление, масло Motul, развал под быструю конфигурацию Игоры. Готовим машину к четвёртому этапу.',
    date: Date.parse('2026-08-20')
  },
  {
    garage_car: bmw_m2,
    title: 'Обкатка новой выхлопной системы',
    content: 'Поставил выхлоп Akrapovic Evolution, потеряли 6 кг. Звук стал жёстче, на верхах добавилась отзывчивость. Прогресс на паре десятых.',
    date: Date.parse('2026-07-15'),
    onboard_video_url: 'https://www.rutube.ru/video/8a1b2c3d4e5f6g7h8i9j/'
  },
  {
    garage_car: mazda_mx5,
    title: 'MX-5 на ADM Raceway: учим дрифт-коридор',
    content: 'Откатали три часа в любительской группе. Идеальная машина, чтобы учиться контролировать скольжение. Рекомендую всем, кто только выходит на кольцо.',
    date: Date.parse('2026-06-05'),
    onboard_video_url: 'https://www.youtube.com/watch?v=9bZkp7q19f0'
  }
].each do |attrs|
  LogbookEntry.find_by(garage_car: attrs[:garage_car], title: attrs[:title]) ||
    LogbookEntry.create!(attrs)
end

# 9. Blog articles & comments
article_data = [
  {
    user: pilot_user,
    title: 'Первый трек-день: что взять с собой и чего ждать',
    category: 'guide',
    summary: 'Практический чек-лист для тех, кто выезжает на кольцо впервые: экипировка, техосмотр, разбор трассы, работа с инструктором.',
    content: "Первый трек-день — событие, к которому стоит подготовиться. Начну с экипировки: минимальный набор — шлем класса SA2015 или FIA 8859 (часто дают в прокат), удобные неширокие кроссовки, футболка с длинным рукавом из натуральной ткани.\n\nТехника: техосмотр на трек-днях TrackDays включает уровни тормозной жидкости, износ колодок, давление и остаток протектора шин. Возьмите запасной комплект колодок, если едете больше двух сессий.\n\nНа трассе: первые два выезда — только за инструктором, разучиваем точки торможения и апексы. Не гонитесь за временем: задача первых дней — стабильные чистые круги, а не личник. И обязательно пейте воду: жара и концентрация выматывают быстрее, чем кажется.",
    cover_image_url: 'https://picsum.photos/1200/630?random=11'
  },
  {
    user: organizer_user,
    title: 'Как прошёл августовский трек-день на Moscow Raceway',
    category: 'report',
    summary: '43 экипажа, три группы, солнце и рекорд посещаемости сезона. Отчёт организатора с цифрами и планами.',
    content: "Отчёт о прошедшем трек-дне: 43 экипажа в трёх группах (новички, продвинутые, Time Attack). Погода позволила откатать все шесть слотов без единого красного флага.\n\nОтдельное спасибо команде механиков: два обращения к выездной помощи (замена колодок и правка развала) уложились в обеденный перерыв.\n\nПо обратной связи: 92% участников готовы вернуться. Следующий трек-день на Игоре Драйве — с таблицей расписания на календаре сайта.",
    cover_image_url: 'https://picsum.photos/1200/630?random=12'
  },
  {
    user: pilot_user,
    title: 'Настройка подвески под Игора Драйв: компромиссы быстрой конфигурации',
    category: 'setup',
    summary: 'Разбор настроек жёсткости, клиренса и антиролл-баров под быструю конфигурацию автодрома с двумя длинными прямыми.',
    content: "Игора Драйв в быстрой конфигурации требует баланса между сцеплением в шпильке и стабильностью на прямых. Мой рабочий сетап для WRX STI: передние пружины 10 кг/мм, задние 8 кг/мм, клиренс 100 мм.\n\nАнтиролл-бары: перед жёстче на два клика от среднего, зад мягче — машина охотнее поворачивает на входе, но следите за перегревом внешнего переднего колеса в длинных связках.\n\nДавления начинаем с 2.2 бар холодными и выходим на 2.4–2.5 в рабочих. Если заднее внешнее уходит выше 2.6 — смягчайте задний ARB.",
    cover_image_url: 'https://picsum.photos/1200/630?random=13'
  },
  {
    user: admin_user,
    title: 'Igora Drive открывает новую конфигурацию трассы',
    category: 'news',
    summary: 'Автодром ввёл в эксплуатацию дополнительную связку поворотов: календарь трек-дней обновлён.',
    content: "Автодром Igora Drive ввёл в эксплуатацию дополнительную конфигурацию со связкой поворотов 12–15, увеличивающей полную длину круга до 5.18 км.\n\nДля участников трек-дней это означает новые точки торможения в секторе три: связка техничная, с перепадом высот, стоит отработать её на спокойных кругах.\n\nКалендарь на сайте уже обновлён через автоматический синк с расписанием автодромов.",
    cover_image_url: 'https://picsum.photos/1200/630?random=14'
  },
  {
    user: pilot_user,
    title: 'Видео-разбор: три ошибки новичков в шпильке Игоры',
    category: 'guide',
    summary: 'Позиционирование, торможение и взгляд: разбираем на бортовых видео с пояснениями.',
    content: "Шпилька Igora Drive — место, где теряется больше всего времени. Ошибка первая: поздний вход, из-за которого теряется весь выход. Ошибка вторая: торможение в самой шпильке вместо торможения до неё.\n\nОшибка третья — взгляд. В медленном повороте важно смотреть на точку выхода как можно раньше: руки сами доведут машину.\n\nВ приложении к статье — три бортовых видео: правильный проход и два типовых промаха. Сравнивайте со своими логами трек-дней.",
    cover_image_url: 'https://picsum.photos/1200/630?random=15'
  },
  {
    user: organizer_user,
    title: 'REC объявил календарь на следующий сезон',
    category: 'news',
    summary: 'Russian Endurance Challenge опубликовал пять этапов, включая 6-часовую гонку на Игоре Драйв.',
    content: "Серия REC опубликовала предварительный календарь: пять этапов от Смоленска до Казани, финал — 6-часовая гонка на выносливость на Igora Drive.\n\nРегистрация экипажей откроется в феврале. Для команд TrackDays действует клубная квота на места в паддоке — детали у организаторов.",
    cover_image_url: 'https://picsum.photos/1200/630?random=16'
  }
].map do |attrs|
  Article.find_by(title: attrs[:title]) || Article.create!(attrs.merge(published: true, published_at: 3.days.ago))
end

article_1, article_2, article_3, article_4, article_5, article_6 = article_data

[
  { article: article_1, user: pilot_user, body: 'Отличный чек-лист! Добавил бы ещё пункт про запас тормозной жидкости DOT4 — у меня на ADM её хватило ровно на день.' },
  { article: article_1, user: organizer_user, body: 'Спасибо за статью. Подтверждаю про прокат шлемов: на наших трек-днях он включён в стоимость для новичков.' },
  { article: article_2, user: pilot_user, body: 'Было здорово! Группа Time Attack работала как часы, спасибо организаторам за оперативные брифинги.' },
  { article: article_3, user: admin_user, body: 'Полезно. Добавьте, пожалуйста, рекомендуемые давления для холодной погоды — в октябре окно сильно сдвигается.' },
  { article: article_3, user: organizer_user, body: 'Хороший разбор. Для FWD-техники компромиссы другие — может, сделаете отдельную статью?' },
  { article: article_4, user: pilot_user, body: 'Новая связка реально интересная, откатал на симуляторе — перепады высот ощущаются даже в AC.' },
  { article: article_5, user: organizer_user, body: 'Ссылка на второе видео с ошибкой торможения — точнее некуда. Сам так терял полторы секунды.' },
  { article: article_6, user: pilot_user, body: 'Клубная квота на паддок — отличная новость, будем собирать два экипажа от Apex Club.' }
].each do |attrs|
  Comment.find_by(article: attrs[:article], user: attrs[:user], body: attrs[:body]) ||
    Comment.create!(attrs)
end

# 10. Media videos
[
  {
    title: 'Борт: лучший круг WRX STI на Игора Драйв (1:44.3)',
    video_url: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
    platform: 'youtube',
    category: 'onboard',
    description: 'Бортовая камера Алексея Петрова, быстрый круг Time Attack.',
    thumbnail_url: 'https://picsum.photos/640/360?random=21',
    track: igora_drive,
    pilot: pilot3
  },
  {
    title: 'Борт: Porsche GT3 на Moscow Raceway, трек-день',
    video_url: 'https://vkvideo.ru/video-12345678_456239017',
    platform: 'vk',
    category: 'onboard',
    description: 'Сессия быстрой группы, чистый круг без трафика.',
    thumbnail_url: 'https://picsum.photos/640/360?random=22',
    track: moscow_raceway,
    pilot: pilot4
  },
  {
    title: 'Трансляция: этап РСКГ, Гран-При Москвы',
    video_url: 'https://www.rutube.ru/video/8a1b2c3d4e5f6g7h8i9j/',
    platform: 'rutube',
    category: 'broadcast',
    description: 'Полная запись гонки СМП РСКГ Туринг, первый этап сезона 2026.',
    thumbnail_url: 'https://picsum.photos/640/360?random=23',
    track: moscow_raceway,
    pilot: nil
  },
  {
    title: 'Трансляция: 4-часовая гонка REC на Смоленском кольце',
    video_url: 'https://www.youtube.com/watch?v=9bZkp7q19f0',
    platform: 'youtube',
    category: 'broadcast',
    description: 'Прямой эфир REC, борьба за подиум в последних часах.',
    thumbnail_url: 'https://picsum.photos/640/360?random=24',
    track: smolensk_ring,
    pilot: nil
  },
  {
    title: 'Урок: техника прохождения шпильки NRing',
    video_url: 'https://www.youtube.com/watch?v=2Vv-BfVoq4g',
    platform: 'youtube',
    category: 'tutorial',
    description: 'Инструкторский разбор: вход, апекс, выход и типовые ошибки.',
    thumbnail_url: 'https://picsum.photos/640/360?random=25',
    track: nring,
    pilot: nil
  },
  {
    title: 'Борт: Clio Cup V на ADM Raceway, любительская группа',
    video_url: 'https://vkvideo.ru/video-87654321_456239111',
    platform: 'vk',
    category: 'onboard',
    description: 'Первый трек-день Григория Бурлуцкого на кубковой технике.',
    thumbnail_url: 'https://picsum.photos/640/360?random=26',
    track: adm_raceway,
    pilot: pilot2
  }
].each do |attrs|
  MediaVideo.find_by(title: attrs[:title]) || MediaVideo.create!(attrs)
end

# 11. Sim racing: AC servers, lap records, mods, simulator slots
[
  {
    track: moscow_raceway,
    name: 'TrackDays • Moscow Raceway Training',
    server_ip: '95.163.255.10',
    http_port: 8081,
    tcp_port: 9600,
    track_name: 'moscow_raceway',
    track_config: 'default',
    capacity: 24,
    online_drivers: 9,
    cars_list: 'BMW M4 GT3, Porsche 911 GT3 R, AMG GT3 Evo',
    password: 'td-mrw-2026',
    status: 'online'
  },
  {
    track: igora_drive,
    name: 'TrackDays • Igora Drive Practice',
    server_ip: '95.163.255.11',
    http_port: 8082,
    tcp_port: 9601,
    track_name: 'igora_drive',
    track_config: 'fast',
    capacity: 20,
    online_drivers: 5,
    cars_list: 'Subaru WRX STI, BMW M2 CS Racing, Mazda MX-5 Cup',
    password: 'td-igora-2026',
    status: 'online'
  },
  {
    track: nring,
    name: 'TrackDays • NRing Free Roam',
    server_ip: '95.163.255.12',
    http_port: 8083,
    tcp_port: 9602,
    track_name: 'nring',
    track_config: 'default',
    capacity: 32,
    online_drivers: 14,
    cars_list: 'Открытый список: GT3, GTE, TCR, кубковые классы',
    password: nil,
    status: 'online'
  }
].each do |attrs|
  SimServer.find_by(name: attrs[:name]) || SimServer.create!(attrs)
end

[
  { pilot: pilot3, track: igora_drive, driver_name: 'Алексей Петров', car_name: 'Subaru WRX STI Spec-C', lap_time: 117.504, sector_1: 38.1, sector_2: 44.2, sector_3: 35.2, tire_compound: 'Soft', record_date: Date.parse('2026-08-28') },
  { pilot: nil, track: igora_drive, driver_name: 'iKorzh', car_name: 'Porsche 911 GT3 R', lap_time: 118.320, sector_1: 38.6, sector_2: 44.5, sector_3: 35.2, tire_compound: 'Soft', record_date: Date.parse('2026-08-30') },
  { pilot: nil, track: moscow_raceway, driver_name: 'simRacer_77', car_name: 'BMW M4 GT3', lap_time: 101.415, sector_1: 30.2, sector_2: 40.0, sector_3: 31.2, tire_compound: 'Medium', record_date: Date.parse('2026-09-01') },
  { pilot: nil, track: moscow_raceway, driver_name: 'vitek_sim', car_name: 'AMG GT3 Evo', lap_time: 101.987, sector_1: 30.4, sector_2: 40.3, sector_3: 31.3, tire_compound: 'Medium', record_date: Date.parse('2026-09-02') },
  { pilot: nil, track: nring, driver_name: 'frostGT', car_name: 'AMG GT3 Evo', lap_time: 98.774, sector_1: 28.9, sector_2: 37.1, sector_3: 32.7, tire_compound: 'Soft', record_date: Date.parse('2026-08-15') },
  { pilot: nil, track: nring, driver_name: 'mr_TT', car_name: 'BMW M4 GT3', lap_time: 99.130, sector_1: 29.0, sector_2: 37.3, sector_3: 32.8, tire_compound: 'Soft', record_date: Date.parse('2026-08-15') },
  { pilot: nil, track: smolensk_ring, driver_name: 'iKorzh', car_name: 'Ferrari 488 GT3', lap_time: 110.208, sector_1: 33.1, sector_2: 42.0, sector_3: 35.1, tire_compound: 'Soft', record_date: Date.parse('2026-07-20') },
  { pilot: nil, track: smolensk_ring, driver_name: 'spectre_rx', car_name: 'Porsche 911 GT3 R', lap_time: 110.852, sector_1: 33.3, sector_2: 42.2, sector_3: 35.4, tire_compound: 'Soft', record_date: Date.parse('2026-07-21') }
].each do |attrs|
  SimLapRecord.find_by(track: attrs[:track], driver_name: attrs[:driver_name], car_name: attrs[:car_name]) ||
    SimLapRecord.create!(attrs)
end

[
  {
    title: 'Moscow Raceway 2024 — Laser Scan',
    mod_type: 'track',
    author: 'TrackDays Sim Team',
    version: '2.4',
    download_url: 'https://example.com/mods/moscow_raceway_v24.7z',
    image_url: 'https://picsum.photos/640/360?random=31',
    description: 'Лазерная развёртка Moscow Raceway, актуальная конфигурация с 2024 года. Совместима с AC 1.16+.'
  },
  {
    title: 'Igora Drive — Fast Circuit',
    mod_type: 'track',
    author: 'TrackDays Sim Team',
    version: '1.9',
    download_url: 'https://example.com/mods/igora_drive_v19.7z',
    image_url: 'https://picsum.photos/640/360?random=32',
    description: 'Быстрая конфигурация Игоры Драйв с перепадами высот и точными поребриками.'
  },
  {
    title: 'BMW M4 GT3 (EVO BOP)',
    mod_type: 'car',
    author: 'SimDreams',
    version: '3.1',
    download_url: 'https://example.com/mods/bmw_m4_gt3_v31.7z',
    image_url: 'https://picsum.photos/640/360?random=33',
    description: 'BMW M4 GT3 с актуальным балансом производительности для клубных гонок.'
  },
  {
    title: 'Porsche 911 GT3 R (992)',
    mod_type: 'car',
    author: 'SimDreams',
    version: '2.2',
    download_url: 'https://example.com/mods/porsche_992_gt3r_v22.7z',
    image_url: 'https://picsum.photos/640/360?random=34',
    description: 'Porsche 911 GT3 R поколения 992: детальная физика подвески и тормозов.'
  },
  {
    title: 'NRing — Night Lighting Pack',
    mod_type: 'track',
    author: 'NightMods RU',
    version: '1.2',
    download_url: 'https://example.com/mods/nring_night_v12.7z',
    image_url: 'https://picsum.photos/640/360?random=35',
    description: 'Пакет ночного освещения NRing для вечерних тренировок.'
  }
].each do |attrs|
  SimMod.find_by(title: attrs[:title]) || SimMod.create!(attrs)
end

[
  {
    name: 'Риг #1 — Fanatec DD2 + тройной 32"',
    specs: 'Podium DD2, пьедал Mega Shifter, кресло Next Level Racing GTtrack, тройной монитор 32" 1440p.',
    hourly_rate_rub: 1500,
    active: true
  },
  {
    name: 'Риг #2 — Simucube 2 Pro + 49" ультравайд',
    specs: 'Simucube 2 Pro, пьедал Heusinkveld Sprint, кресло Trak Racer, Samsung 49" Odyssey G9.',
    hourly_rate_rub: 1800,
    active: true
  },
  {
    name: 'Риг #3 — Moza R12 + VR2',
    specs: 'Moza R12, пьедал Moza CRP, VR Pimax 5K Plus, кресло Recaro.',
    hourly_rate_rub: 2500,
    active: true
  }
].each do |attrs|
  SimulatorSlot.find_by(name: attrs[:name]) || SimulatorSlot.create!(attrs)
end

# 12. Marketplace categories & listings
cat_cars = MarketCategory.find_by(slug: 'race-cars') || MarketCategory.create!(name: 'Гоночные автомобили (Track-tools)', slug: 'race-cars', position: 1)
cat_rent = MarketCategory.find_by(slug: 'rent-cars') || MarketCategory.create!(name: 'Аренда спортивной техники', slug: 'rent-cars', position: 2)
cat_parts = MarketCategory.find_by(slug: 'performance-parts') || MarketCategory.create!(name: 'Запчасти и спортивный тюнинг', slug: 'performance-parts', position: 3)
cat_tires = MarketCategory.find_by(slug: 'wheels-and-tires') || MarketCategory.create!(name: 'Колеса и шины (слики / полуслики)', slug: 'wheels-and-tires', position: 4)
cat_safety = MarketCategory.find_by(slug: 'safety-and-gear') || MarketCategory.create!(name: 'Экипировка и безопасность FIA', slug: 'safety-and-gear', position: 5)
cat_logistics = MarketCategory.find_by(slug: 'logistics-and-trailers') || MarketCategory.create!(name: 'Гоночная логистика и прицепы', slug: 'logistics-and-trailers', position: 6)

[
  {
    market_category: cat_cars,
    pilot: pilot4,
    garage_car: porsche_gt3,
    deal_type: 'sale',
    title: 'Porsche 911 GT3 (992) Clubsport Package',
    description: 'Идеальное состояние. Полный заводской Clubsport пакет: каркас безопасности по приложению FIA, карбоновые ковши, 6-точечные ремни Schroth, система пожаротушения. Обслужена у официального дилера, пробег 12 000 км, 4 трек-дня на Moscow Raceway.',
    price: 24500000,
    city: 'Москва',
    contact_name: 'Михаил Степанов',
    contact_phone: '+7 (916) 111-22-33',
    contact_telegram: 'stepanov_gt3',
    image_url: 'https://images.unsplash.com/photo-1614162692292-7ac56d7f7f1e?auto=format&fit=crop&w=1200&q=80'
  },
  {
    market_category: cat_rent,
    pilot: pilot1,
    garage_car: audi_rs3,
    deal_type: 'rent',
    title: 'Аренда Audi RS3 LMS TCR "Под ключ" на этап РСКГ / трек-день',
    description: 'Боевая техника класса TCR с полной технической поддержкой команды инженеров и механиков. В стоимость аренды входит: доставка на автодром, боевой комплект сликов Yokohama, телеметрия с разбором тренером, топливо.',
    price: 350000,
    price_period: 'per_trackday',
    city: 'Moscow Raceway / Игора Драйв',
    contact_name: 'LUKOIL Racing Customer Service',
    contact_phone: '+7 (495) 777-88-99',
    contact_telegram: 'lukoilracing_rent',
    image_url: 'https://images.unsplash.com/photo-1541348263662-e0c8de4259ba?auto=format&fit=crop&w=1200&q=80'
  },
  {
    market_category: cat_tires,
    pilot: pilot3,
    deal_type: 'sale',
    title: 'Комплект полусликов Nankang AR-1 265/35 R18 (новый)',
    description: 'Новый комплект 4 шт, свежий год выпуска. Идеальный компаунд для сухих сессий Time Attack. Хранение в отапливаемом боксе.',
    price: 98000,
    city: 'Москва',
    contact_name: 'Алексей Петров',
    contact_phone: '+7 (926) 333-44-55',
    contact_telegram: 'petrov_timeattack',
    image_url: 'https://images.unsplash.com/photo-1578844251758-2f71da64c96f?auto=format&fit=crop&w=1200&q=80'
  },
  {
    market_category: cat_safety,
    deal_type: 'want',
    title: 'Куплю гоночный комбинезон OMP / Sparco омологация 8856-2018 (размер 52)',
    description: 'Ищу новый или в отличном состоянии комбинезон для участия в сезоне REC. Желательно темные цвета, действующая омологация FIA.',
    price: 60000,
    city: 'Санкт-Петербург',
    contact_name: 'Дмитрий Гончаров',
    contact_phone: '+7 (981) 555-12-34',
    contact_telegram: 'goncharov_rec',
    image_url: 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?auto=format&fit=crop&w=1200&q=80'
  },
  {
    market_category: cat_parts,
    pilot: pilot3,
    deal_type: 'sale',
    title: 'Тормозные диски AP Racing Pro 5000+ (пара, новые)',
    description: 'Новая пара вентилируемых дисков AP Racing для передней оси, Fit: Subaru STI Spec-C и аналогичные тормозные узлы. Хранились в боксе.',
    price: 120000,
    city: 'Москва',
    contact_name: 'Алексей Петров',
    contact_phone: '+7 (926) 333-44-55',
    contact_telegram: 'petrov_timeattack',
    image_url: 'https://images.unsplash.com/photo-1486262715619-67b85e0b08d3?auto=format&fit=crop&w=1200&q=80'
  },
  {
    market_category: cat_logistics,
    pilot: pilot4,
    deal_type: 'sale',
    title: 'Прицеп Brian James A4 (4.5 т) с оборудованием',
    description: 'Прочный гоночный трейлер на 4 колеса/2 автомобиля, лебёдка, аппарели, полный комплект стяжных ремней. Резина почти новая.',
    price: 890000,
    city: 'Казань',
    contact_name: 'Михаил Степанов',
    contact_phone: '+7 (916) 111-22-33',
    contact_telegram: 'stepanov_gt3',
    image_url: 'https://images.unsplash.com/photo-1568605117036-5fe5e7bab0b7?auto=format&fit=crop&w=1200&q=80'
  }
].each do |attrs|
  MarketListing.find_by(title: attrs[:title]) || MarketListing.create!(attrs)
end

puts "Successfully seeded (idempotently):"
puts "- #{Track.count} Tracks"
puts "- #{User.count} Users (#{User.where(role: 'admin').count} admin)"
puts "- #{Team.count} Teams, #{Pilot.count} Pilots"
puts "- #{Article.count} Articles with #{Comment.count} Comments"
puts "- #{MediaVideo.count} Media videos"
puts "- #{Championship.count} Championships (#{ChampionshipSeason.count} seasons, #{ChampionshipStage.count} stages, #{ChampionshipStanding.count} standings)"
puts "- #{TimingSession.count} Timing sessions with #{LapResult.count} lap records"
puts "- #{GpsDynoRun.count} GPSDyno runs"
puts "- #{GarageCar.count} Garage cars with #{LogbookEntry.count} logbook entries"
puts "- #{SimServer.count} Sim servers, #{SimLapRecord.count} Sim lap records, #{SimMod.count} Sim mods, #{SimulatorSlot.count} Simulator slots"
puts "- #{MarketCategory.count} Market categories, #{MarketListing.count} Market listings"
