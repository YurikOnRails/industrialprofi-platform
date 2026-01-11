# frozen_string_literal: true

# Seed данные для тестирования матрицы компетенций
# Запуск: rails db:seed:replant RAILS_ENV=development

puts "🌱 Создание тестовых данных для матрицы компетенций..."

# Очистка старых данных
puts "\n🗑️  Очистка старых данных..."
UserProgress.destroy_all
PositionRequirement.destroy_all
SkillCategory.destroy_all
Skill.update_all(skill_category_id: nil)

# ========================================
# 1️⃣  СОЗДАНИЕ КАТЕГОРИЙ НАВЫКОВ
# ========================================
puts "\n📊 Создаем категории навыков..."

categories = [
  { name: "Промышленная безопасность", slug: "safety", icon: "🛡️", color: "red", position: 1 },
  { name: "Программирование ПЛК", slug: "plc", icon: "💻", color: "blue", position: 2 },
  { name: "SCADA системы", slug: "scada", icon: "📊", color: "green", position: 3 },
  { name: "Промышленные сети", slug: "networks", icon: "🌐", color: "purple", position: 4 },
  { name: "Электротехника", slug: "electrical", icon: "⚡", color: "amber", position: 5 }
]

created_categories = {}
categories.each do |cat_data|
  category = SkillCategory.create!(cat_data)
  created_categories[cat_data[:slug]] = category
  puts "  ✅ #{category.name}"
end

# ========================================
# 2️⃣  ПРИВЯЗКА НАВЫКОВ К КАТЕГОРИЯМ
# ========================================
puts "\n🔗 Привязываем существующие навыки к категориям..."

skill_mappings = {
  "basics" => "safety",
  "hardware" => "plc",
  "iec" => "plc",
  "ide" => "plc",
  "modbus" => "networks",
  "protocols" => "networks",
  "advanced" => "scada"
}

skill_mappings.each do |skill_key, category_slug|
  skill = Skill.find_by(key: skill_key)
  category = created_categories[category_slug]
  
  if skill && category
    skill.update!(skill_category: category)
    puts "  ✅ '#{skill.title}' → #{category.name}"
  end
end

# ========================================
# 3️⃣  СОЗДАНИЕ КОМПЕТЕНЦИЙ ДЛЯ СОТРУДНИКОВ
# ========================================
puts "\n🎯 Создаем компетенции для сотрудников..."

# Получаем организацию и пользователей
org = Organization.find_by(name: 'ООО "ПромАвтоматика"')
admin = User.find_by(email_address: "admin@industrialprofi.com")
engineer = User.find_by(email_address: "engineer@example.com")
student = User.find_by(email_address: "student@test.com")

if org && engineer
  puts "\n  👨‍💻 Инженер (#{engineer.email_address}):"
  
  # Высокий уровень по ПЛК
  [
    { key: "hardware", level: 4, cert_days: 365, required: true },
    { key: "iec", level: 5, cert_days: 730, required: true },
    { key: "ide", level: 4, cert_days: 365, required: false }
  ].each do |data|
    skill = Skill.find_by(key: data[:key])
    next unless skill
    
    progress = UserProgress.create!(
      user: engineer,
      skill: skill,
      status: :completed,
      competency_level: data[:level],
      certificate_expiry_date: data[:cert_days].days.from_now,
      certificate_number: "ENG-#{rand(10000..99999)}",
      required_for_position: data[:required],
      completed_at: rand(30..180).days.ago,
      verified_at: rand(30..180).days.ago,
      verified_by: admin&.id
    )
    
    puts "    ✅ #{skill.title}: уровень #{progress.competency_level} (#{progress.competency_badge[:label]})"
  end
  
  # Средний уровень по безопасности (скоро истекает!)
  basics_skill = Skill.find_by(key: "basics")
  if basics_skill
    progress = UserProgress.create!(
      user: engineer,
      skill: basics_skill,
      status: :completed,
      competency_level: 2,
      certificate_expiry_date: 20.days.from_now, # Истекает через 20 дней!
      certificate_number: "SAFETY-#{rand(10000..99999)}",
      required_for_position: true,
      completed_at: 11.months.ago,
      verified_at: 11.months.ago,
      verified_by: admin&.id
    )
    
    puts "    ⚠️  #{basics_skill.title}: уровень #{progress.competency_level} (истекает через 20 дней!)"
  end
end

if org && student
  puts "\n  🎓 Студент (#{student.email_address}):"
  
  # Начальный уровень
  [
    { key: "basics", level: 1, status: :completed },
    { key: "hardware", level: 1, status: :in_progress },
    { key: "iec", level: 0, status: :not_started }
  ].each do |data|
    skill = Skill.find_by(key: data[:key])
    next unless skill
    
    progress = UserProgress.create!(
      user: student,
      skill: skill,
      status: data[:status],
      competency_level: data[:level],
      completed_at: data[:status] == :completed ? 1.week.ago : nil
    )
    
    puts "    📚 #{skill.title}: #{data[:status]} (уровень #{data[:level]})"
  end
end

# Создаем дополнительного пользователя с истекшим сертификатом
manager = User.find_by(email_address: "manager@factory.com")
if manager
  # Переносим в организацию ПромАвтоматика для теста
  Membership.find_or_create_by!(user: manager, organization: org) do |m|
    m.role = :member
  end
  
  puts "\n  👔 Менеджер (#{manager.email_address}):"
  
  basics_skill = Skill.find_by(key: "basics")
  if basics_skill
    progress = UserProgress.create!(
      user: manager,
      skill: basics_skill,
      status: :completed,
      competency_level: 1,
      certificate_expiry_date: 30.days.ago, # ИСТЕК!
      certificate_number: "MGR-#{rand(10000..99999)}",
      required_for_position: true,
      completed_at: 1.year.ago,
      verified_at: 1.year.ago,
      verified_by: admin&.id
    )
    
    puts "    🔴 #{basics_skill.title}: уровень #{progress.competency_level} (СЕРТИФИКАТ ИСТЕК!)"
  end
end

# ========================================
# 4️⃣  СОЗДАНИЕ ТРЕБОВАНИЙ К ДОЛЖНОСТЯМ
# ========================================
puts "\n📋 Создаем требования к должностям..."

if org
  requirements = [
    # Инженер АСУ ТП
    { position: "Инженер АСУ ТП", skill_key: "hardware", level: 4, mandatory: true },
    { position: "Инженер АСУ ТП", skill_key: "iec", level: 4, mandatory: true },
    { position: "Инженер АСУ ТП", skill_key: "basics", level: 2, mandatory: true },
    { position: "Инженер АСУ ТП", skill_key: "modbus", level: 3, mandatory: false },
    
    # Техник
    { position: "Техник", skill_key: "basics", level: 2, mandatory: true },
    { position: "Техник", skill_key: "hardware", level: 2, mandatory: true }
  ]
  
  requirements.each do |req_data|
    skill = Skill.find_by(key: req_data[:skill_key])
    next unless skill
    
    requirement = PositionRequirement.find_or_create_by!(
      organization: org,
      skill: skill
    ) do |req|
      req.position_name = req_data[:position]
      req.required_level = req_data[:level]
      req.mandatory = req_data[:mandatory]
    end
    
    mandatory_text = req_data[:mandatory] ? "(обязательно)" : "(желательно)"
    puts "  ✅ #{req_data[:position]}: #{skill.title} - уровень #{req_data[:level]} #{mandatory_text}"
  end
end

# ========================================
# 📊 СТАТИСТИКА
# ========================================
puts "\n" + "=" * 60
puts "✅ ТЕСТОВЫЕ ДАННЫЕ СОЗДАНЫ!"
puts "=" * 60

puts "\n📊 Статистика:"
puts "  • Категорий навыков: #{SkillCategory.count}"
puts "  • Навыков с категориями: #{Skill.where.not(skill_category_id: nil).count}"
puts "  • Компетенций создано: #{UserProgress.with_competency.count}"
puts "  • Экспертов (уровень 4-5): #{UserProgress.experts.count}"
puts "  • Истекающих сертификатов: #{UserProgress.expiring_soon.count}"
puts "  • Истекших сертификатов: #{UserProgress.expired.count}"
puts "  • Требований к должностям: #{PositionRequirement.count}"

puts "\n🔗 Доступ к матрице компетенций:"
puts "  URL: http://localhost:3000/competency_matrix"
puts "  Войдите как: admin@industrialprofi.com"
puts "  Пароль: password123"

puts "\n📝 Что вы увидите:"
puts "  • Инженер: 4 компетенции (1 истекает скоро)"
puts "  • Студент: 2 компетенции (начальный уровень)"
puts "  • Менеджер: 1 компетенция (ИСТЕКЛА)"
puts "\n"
