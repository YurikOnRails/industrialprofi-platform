# frozen_string_literal: true

# Seed данные для IndustrialPROFI
# Запуск: rails db:seed
#
# Структура:
#   01_organizations.rb — организации
#   02_users.rb        — пользователи и членства
#   03_skill_categories.rb — категории (допуски + компетенции)
#   04_roadmaps.rb     — импорт из YAML
#   05_positions.rb    — должности и требования
#   06_user_progress.rb — тестовый прогресс

puts "\n" + "=" * 60
puts "🌱 IndustrialPROFI — загрузка тестовых данных"
puts "=" * 60

# Загружаем базовые seed файлы (01-04)
base_seeds = Dir[Rails.root.join("db/seeds/0[1-4]*.rb")].sort
base_seeds.each do |file|
  puts "\n📦 #{File.basename(file)}"
  load file
end

# Импортируем дорожные карты из YAML (создаёт навыки)
puts "\n📥 Импорт дорожных карт из YAML..."
Dir.glob(Rails.root.join("data/roadmaps/*.yaml")).each do |yaml_file|
  next if File.basename(yaml_file).start_with?("_")
  Roadmaps::YamlImporter.new(yaml_file).import!
end

# Теперь создаём прогресс и допуски (после того как навыки появились)
progress_seeds = Dir[Rails.root.join("db/seeds/0[5-6]*.rb")].sort
progress_seeds.each do |file|
  puts "\n📦 #{File.basename(file)}"
  load file
end

puts "\n" + "=" * 60
puts "✅ ГОТОВО!"
puts "=" * 60

puts "\n📊 Статистика:"
puts "  • Организации: #{Organization.count}"
puts "  • Пользователи: #{User.count}"
puts "  • Членства: #{Membership.count}"
puts "  • Категории навыков: #{SkillCategory.count}"
puts "  • Навыки: #{Skill.count}"
puts "  • Дорожные карты: #{Roadmap.count}"
puts "  • Прогресс: #{UserProgress.count}"

puts "\n🔑 Учётные данные для входа:"
puts "-" * 60
puts "Суперадмин:  admin@industrialprofi.com / password"
puts "Руководитель: manager@demo.ru / password"
puts "Инженер:     engineer@demo.ru / password"
puts "-" * 60
puts ""
