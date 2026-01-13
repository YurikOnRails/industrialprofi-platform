# frozen_string_literal: true

# 05_user_progress.rb
# Тестовый прогресс для демонстрации функционала
# Создаётся ПОСЛЕ импорта навыков из YAML

puts "  📊 Создание тестового прогресса..."

# Получаем пользователей
admin = User.find_by(email_address: "admin@industrialprofi.com")
manager = User.find_by(email_address: "manager@demo.ru")
engineer = User.find_by(email_address: "engineer@demo.ru")

# Получаем навыки из automation-engineer roadmap
roadmap = Roadmap.find_by(slug: "automation-engineer")
automation_skills = roadmap ? Skill.where(roadmap_id: roadmap.id).limit(10) : []

return if automation_skills.empty?

puts "     Найдено #{automation_skills.count} навыков для прогресса"

# ========================================
# ИНЖЕНЕР — активный сотрудник с прогрессом
# ========================================
if engineer
  puts "\n     👨‍💻 Инженер (#{engineer.email_address}):"

  # Берём первые 5 навыков и создаём разный прогресс
  automation_skills.first(5).each_with_index do |skill, index|
    progress = UserProgress.find_or_initialize_by(user: engineer, skill: skill)

    case index
    when 0
      # Verified — подтверждён руководителем
      progress.assign_attributes(
        status: :completed,
        competency_level: 4,
        completed_at: 2.months.ago,
        verified_at: 1.month.ago,
        verified_by: admin&.id
      )
      puts "        ✅ #{skill.title} — подтверждён (уровень 4)"
    when 1
      # Также verified
      progress.assign_attributes(
        status: :completed,
        competency_level: 3,
        completed_at: 3.months.ago,
        verified_at: 2.months.ago,
        verified_by: admin&.id
      )
      puts "        ✅ #{skill.title} — подтверждён (уровень 3)"
    when 2
      # Pending — ожидает проверки
      progress.assign_attributes(
        status: :submitted,
        competency_level: 2,
        completed_at: 1.week.ago
      )
      puts "        🟡 #{skill.title} — на проверке"
    when 3
      # In progress — в процессе изучения
      progress.assign_attributes(
        status: :in_progress,
        competency_level: 1
      )
      puts "        🔵 #{skill.title} — в процессе"
    when 4
      # Not started — не начато
      progress.assign_attributes(
        status: :not_started,
        competency_level: 0
      )
      puts "        ⚪ #{skill.title} — не начато"
    end

    progress.save!
  end
end

# ========================================
# РУКОВОДИТЕЛЬ — базовые допуски
# ========================================
if manager
  puts "\n     👔 Руководитель (#{manager.email_address}):"

  # Берём 2 навыка
  automation_skills.first(2).each_with_index do |skill, index|
    progress = UserProgress.find_or_initialize_by(user: manager, skill: skill)

    progress.assign_attributes(
      status: :completed,
      competency_level: 2,
      completed_at: 6.months.ago,
      verified_at: 5.months.ago,
      verified_by: admin&.id
    )

    puts "        ✅ #{skill.title} — подтверждён (уровень 2)"
    progress.save!
  end
end

puts "\n     📈 Создано #{UserProgress.count} записей прогресса"
