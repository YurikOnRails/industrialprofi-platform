# frozen_string_literal: true

# 01_organizations.rb
# Создание тестовых организаций

puts "  🏢 Создание организаций..."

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
