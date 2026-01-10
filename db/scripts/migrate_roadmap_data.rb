# Скрипт для миграции существующих данных roadmap
# Запустить: bin/rails runner db/scripts/migrate_roadmap_data.rb

puts "🚀 Начинаем миграцию данных roadmap..."

# 1. Связываем навыки с roadmap через topic
puts "\n📊 Шаг 1: Связываем навыки с roadmap через topic..."
updated_count = 0

Skill.includes(topic: :roadmap).find_each do |skill|
  if skill.topic&.roadmap && skill.roadmap_id.nil?
    skill.update_column(:roadmap_id, skill.topic.roadmap.id)
    updated_count += 1
    print "."
  end
end

puts "\n✅ Обновлено навыков: #{updated_count}"

# 2. Инициализация пустого position_data для навыков без позиции
puts "\n📊 Шаг 2: Инициализация position_data для навыков..."
skills_without_position = Skill.where(position_data: nil)
puts "Найдено навыков без позиции: #{skills_without_position.count}"

skills_without_position.each_with_index do |skill, index|
  # Располагаем навыки в сетке 5x5
  x = (index %  5) * 250
  y = (index / 5) * 150
  
  skill.update_column(:position_data, { x: x, y: y })
  print "."
end

puts "\n✅ Инициализация позиций завершена"

# 3. Пример создания начальных skill_edges (закомментировано - настройте под свои данные)
puts "\n📊 Шаг 3: Создание примеров skill_edges..."
puts "⚠️  ВНИМАНИЕ: Этот шаг создаёт примерные связи. Настройте под ваши данные или пропустите."

# Раскомментируйте и настройте под свои данные:
=begin
roadmap = Roadmap.find_by(slug: "plc-developer")

if roadmap
  # Пример: Создаём связь "basics -> hardware"
  basics_skill = Skill.find_by(key: "basics")
  hardware_skill = Skill.find_by(key: "hardware")
  
  if basics_skill && hardware_skill
    SkillEdge.find_or_create_by!(
      source_skill: basics_skill,
      target_skill: hardware_skill,
      roadmap: roadmap,
      edge_type: "prerequisite"
    )
    puts "✅ Создана связь: #{basics_skill.title} → #{hardware_skill.title}"
  end
end
=end

puts "\n✅ Пропущено (настройте вручную через Avo или визуальный редактор)"

# 4. Статистика
puts "\n📈 Статистика после миграции:"
puts "━" * 50
puts "Roadmaps: #{Roadmap.count}"
puts "Topics: #{Topic.count}"
puts "Skills: #{Skill.count}"
puts "  - С roadmap_id: #{Skill.where.not(roadmap_id: nil).count}"
  puts "  - С позициями: #{Skill.where.not(position_data: nil).count}"
puts "Skill Edges: #{SkillEdge.count}"
puts "User Progresses: #{UserProgress.count}"
puts "━" * 50

puts "\n✅ Миграция данных завершена!"
puts "\n💡 Следующие шаги:"
puts "1. Откройте Avo и проверьте данные в SkillResource"
puts "2. Создайте связи между навыками через SkillEdgeResource"
puts "3. Используйте визуальный редактор для настройки позиций"
puts "4. Проверьте работу React Flow на странице roadmap\n\n"
