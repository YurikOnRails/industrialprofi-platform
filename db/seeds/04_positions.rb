# frozen_string_literal: true

# 04_positions.rb
# Должности и требования к навыкам

puts "  📋 Создание должностей..."

# Получаем организацию
prom_org = Organization.find_by(name: 'ООО "ПромАвтоматика"')

return unless prom_org

# Создаём должности
positions_data = [
  { name: "Инженер АСУ ТП" },
  { name: "Специалист по охране труда" },
  { name: "Главный энергетик" }
]

positions_data.each do |pos_data|
  position = Position.find_or_create_by!(
    name: pos_data[:name],
    organization: prom_org
  )
  puts "     ✅ #{position.name}"
end

# Требования к должностям будут привязаны после импорта навыков из YAML
# Это делается в 06_user_progress.rb
