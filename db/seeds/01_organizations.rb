# frozen_string_literal: true

# 01_organizations.rb
# Создание тестовых организаций с FFaker

puts "  🏢 Создание организаций..."

# Список организаций разных масштабов и тарифов
organizations = [
  {
    name: 'ООО "ПромАвтоматика"',
    inn: "7701234567",
    tier: 2,              # Pro тариф
    paid_until: 1.year.from_now
  },
  {
    name: 'АО "ЗаводЭнерго"',
    inn: "7702345678",
    tier: 3,              # Enterprise тариф
    paid_until: 2.years.from_now
  },
  {
    name: 'ООО "СибМаш"',
    inn: "5401234567",
    tier: 1,              # Starter тариф
    paid_until: 6.months.from_now
  },
  {
    name: 'АО "НефтеГазПереработка"',
    inn: "7703456789",
    tier: 3,              # Enterprise тариф
    paid_until: 18.months.from_now
  },
  {
    name: 'ООО "УралЭлектроМонтаж"',
    inn: "6601234567",
    tier: 2,              # Pro тариф
    paid_until: 9.months.from_now
  }
]

organizations.each do |org_data|
  org = Organization.find_or_initialize_by(name: org_data[:name])
  org.assign_attributes(org_data)

  if org.save
    puts "     ✅ #{org.name}"
  else
    puts "     ❌ #{org.name}: #{org.errors.full_messages.join(', ')}"
  end
end
