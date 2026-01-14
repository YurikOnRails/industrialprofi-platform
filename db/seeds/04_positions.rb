# frozen_string_literal: true

# 04_positions.rb
# Должности для всех организаций

puts "  📋 Создание должностей..."

# Получаем организации
organizations = {
  prom: Organization.find_by(name: 'ООО "ПромАвтоматика"'),
  factory: Organization.find_by(name: 'АО "ЗаводЭнерго"'),
  sibmash: Organization.find_by(name: 'ООО "СибМаш"'),
  neftegaz: Organization.find_by(name: 'АО "НефтеГазПереработка"'),
  ural: Organization.find_by(name: 'ООО "УралЭлектроМонтаж"')
}

# Должности по организациям
positions_data = {
  prom: [
    "Инженер АСУ ТП",
    "Техник КИПиА",
    "Главный инженер",
    "Электрик",
    "Специалист по охране труда"
  ],
  factory: [
    "Главный энергетик",
    "Электрик",
    "Сварщик",
    "Специалист по охране труда",
    "Мастер цеха"
  ],
  sibmash: [
    "Директор",
    "Сварщик",
    "Электрик"
  ],
  neftegaz: [
    "Начальник службы АСУ ТП",
    "Главный технолог",
    "Инженер АСУ ТП",
    "Инженер КИПиА",
    "Сварщик (трубопроводы)",
    "Специалист по охране труда",
    "Электрик"
  ],
  ural: [
    "Мастер участка",
    "Электромонтёр",
    "Специалист по охране труда"
  ]
}

positions_data.each do |org_key, position_names|
  org = organizations[org_key]
  next unless org

  puts "\n     🏢 #{org.name}:"
  
  position_names.each do |pos_name|
    position = Position.find_or_create_by!(
      name: pos_name,
      organization: org
    )
    puts "        ✅ #{position.name}"
  end
end

puts "\n  📊 Итого должностей: #{Position.count}"
