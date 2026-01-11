# ========================================
# 8️⃣  СОЗДАНИЕ КАТЕГОРИЙ НАВЫКОВ И КОМПЕТЕНЦИЙ
# ========================================
puts "\n📊 Создаем категории навыков для матрицы компетенций..."

skill_categories_data = [
  { name: 'Промышленная безопасность', slug: 'safety', icon: '🛡️', color: 'red', position: 1 },
  { name: 'Программирование ПЛК', slug: 'plc-programming', icon: '💻', color: 'blue', position: 2 },
  { name: 'SCADA системы', slug: 'scada', icon: '📊', color: 'green', position: 3 },
  { name: 'Промышленные сети', slug: 'networks', icon: '🌐', color: 'purple', position: 4 },
  { name: 'Электротехника', slug: 'electrical', icon: '⚡', color: 'amber', position: 5 }
]

created_categories = []

skill_categories_data.each do |cat_data|
  category = SkillCategory.find_or_initialize_by(slug: cat_data[:slug])
  
  if category.new_record?
    category.assign_attributes(cat_data)
    
    if category.save
      created_categories << category
      puts "  ✅ Создана категория: #{category.name}"
    else
      puts "  ❌ Ошибка создания категории #{cat_data[:name]}: #{category.errors.full_messages.join(', ')}"
    end
  else
    created_categories << category
    puts "  ⏭️  Категория уже существует: #{category.name}"
  end
end

# Привязываем существующие навыки к категориям
puts "\n🔗 Привязываем навыки к категориям..."

safety_category = SkillCategory.find_by(slug: 'safety')
plc_category = SkillCategory.find_by(slug: 'plc-programming')
scada_category = SkillCategory.find_by(slug: 'scada')
networks_category = SkillCategory.find_by(slug: 'networks')
electrical_category = SkillCategory.find_by(slug: 'electrical')

# Примеры привязки (адаптируйте под ваши навыки)
skill_category_mapping = {
  'safety-training' => safety_category,
  'electrical-safety' => safety_category,
  'ladder-logic' => plc_category,
  'structured-text' => plc_category,
  'function-blocks' => plc_category,
  'scada-basics' => scada_category,
  'hmi-design' => scada_category,
  'profinet' => networks_category,
  'ethernet-ip' => networks_category,
  'modbus' => networks_category
}

skill_category_mapping.each do |skill_key, category|
  skill = Skill.find_by(key: skill_key)
  if skill && category
    skill.update(skill_category: category)
    puts "  ✅ Навык '#{skill.title}' → #{category.name}"
  end
end

# ========================================
# 9️⃣  СОЗДАНИЕ КОМПЕТЕНЦИЙ ДЛЯ СОТРУДНИКОВ
# ========================================
puts "\n🎯 Создаем компетенции для сотрудников..."

# Получаем организацию и её сотрудников
prom_org = Organization.find_by(name: 'ООО "ПромАвтоматика"')

if prom_org
  # Получаем навыки для компетенций
  safety_skills = Skill.where(skill_category: safety_category).limit(3)
  plc_skills = Skill.where(skill_category: plc_category).limit(5)
  
  # Инженер с высокими компетенциями
  engineer = User.find_by(email_address: 'engineer@example.com')
  
  if engineer
    puts "\n  👨‍💻 Создаем компетенции для #{engineer.email_address}..."
    
    # Высокий уровень по ПЛК
    plc_skills.each_with_index do |skill, index|
      progress = UserProgress.find_or_initialize_by(user: engineer, skill: skill)
      progress.assign_attributes(
        status: :completed,
        competency_level: [3, 4, 5, 4, 3][index], # Разные уровни
        certificate_expiry_date: (index.even? ? 1.year.from_now : 2.years.from_now),
        certificate_number: "CERT-#{rand(10000..99999)}",
        required_for_position: index < 2, # Первые 2 обязательны
        completed_at: rand(1..6).months.ago,
        verified_at: rand(1..6).months.ago,
        verified_by: User.find_by(email_address: 'admin@industrialprofi.com')&.id
      )
      
      if progress.save
        puts "    ✅ #{skill.title}: уровень #{progress.competency_level} (#{progress.competency_badge[:label]})"
      end
    end
    
    # Средний уровень по безопасности
    safety_skills.each_with_index do |skill, index|
      progress = UserProgress.find_or_initialize_by(user: engineer, skill: skill)
      progress.assign_attributes(
        status: :completed,
        competency_level: [2, 3, 2][index],
        certificate_expiry_date: 6.months.from_now, # Скоро истекает!
        certificate_number: "SAFETY-#{rand(10000..99999)}",
        required_for_position: true,
        completed_at: 8.months.ago,
        verified_at: 8.months.ago,
        verified_by: User.find_by(email_address: 'admin@industrialprofi.com')&.id
      )
      
      if progress.save
        puts "    ✅ #{skill.title}: уровень #{progress.competency_level} (истекает через 6 мес)"
      end
    end
  end
  
  # Менеджер с базовыми компетенциями
  manager = User.find_by(email_address: 'manager@factory.com')
  
  if manager
    puts "\n  👔 Создаем компетенции для #{manager.email_address}..."
    
    # Только обязательные навыки безопасности
    safety_skills.first(2).each do |skill|
      progress = UserProgress.find_or_initialize_by(user: manager, skill: skill)
      progress.assign_attributes(
        status: :completed,
        competency_level: 1, # Начальный уровень
        certificate_expiry_date: 3.months.ago, # ИСТЕК!
        certificate_number: "MGR-#{rand(10000..99999)}",
        required_for_position: true,
        completed_at: 1.year.ago,
        verified_at: 1.year.ago,
        verified_by: User.find_by(email_address: 'admin@industrialprofi.com')&.id
      )
      
      if progress.save
        puts "    ⚠️  #{skill.title}: уровень #{progress.competency_level} (СЕРТИФИКАТ ИСТЕК!)"
      end
    end
  end
  
  # Студент - в процессе обучения
  student = User.find_by(email_address: 'student@test.com')
  
  if student && prom_org.users.include?(student)
    puts "\n  🎓 Создаем компетенции для #{student.email_address}..."
    
    plc_skills.first(3).each_with_index do |skill, index|
      progress = UserProgress.find_or_initialize_by(user: student, skill: skill)
      progress.assign_attributes(
        status: [:in_progress, :submitted, :in_progress][index],
        competency_level: [1, 2, 1][index],
        completed_at: index == 1 ? 1.week.ago : nil,
        notes: "В процессе изучения"
      )
      
      if progress.save
        puts "    📚 #{skill.title}: #{progress.status} (уровень #{progress.competency_level})"
      end
    end
  end
end

# ========================================
# 🔟 СОЗДАНИЕ ТРЕБОВАНИЙ К ДОЛЖНОСТЯМ
# ========================================
puts "\n📋 Создаем требования к должностям..."

if prom_org
  position_requirements_data = [
    # Инженер АСУ ТП
    { position: 'Инженер АСУ ТП', skill_key: 'ladder-logic', level: 4, mandatory: true },
    { position: 'Инженер АСУ ТП', skill_key: 'structured-text', level: 3, mandatory: true },
    { position: 'Инженер АСУ ТП', skill_key: 'safety-training', level: 2, mandatory: true },
    { position: 'Инженер АСУ ТП', skill_key: 'profinet', level: 3, mandatory: false },
    
    # Менеджер проектов
    { position: 'Менеджер проектов', skill_key: 'safety-training', level: 1, mandatory: true },
    { position: 'Менеджер проектов', skill_key: 'scada-basics', level: 2, mandatory: false },
  ]
  
  position_requirements_data.each do |req_data|
    skill = Skill.find_by(key: req_data[:skill_key])
    
    if skill
      requirement = PositionRequirement.find_or_initialize_by(
        organization: prom_org,
        skill: skill
      )
      
      requirement.assign_attributes(
        position_name: req_data[:position],
        required_level: req_data[:level],
        mandatory: req_data[:mandatory]
      )
      
      if requirement.save
        mandatory_text = req_data[:mandatory] ? '(обязательно)' : '(желательно)'
        puts "  ✅ #{req_data[:position]}: #{skill.title} - уровень #{req_data[:level]} #{mandatory_text}"
      end
    end
  end
end

puts "\n" + "="*60
puts "✅ SEED ДАННЫЕ ДЛЯ КОМПЕТЕНЦИЙ УСПЕШНО СОЗДАНЫ!"
puts "="*60

puts "\n📊 Статистика компетенций:"
puts "  • Категорий навыков: #{SkillCategory.count}"
puts "  • Компетенций создано: #{UserProgress.with_competency.count}"
puts "  • Экспертов (уровень 4-5): #{UserProgress.experts.count}"
puts "  • Истекающих сертификатов: #{UserProgress.expiring_soon.count}"
puts "  • Истекших сертификатов: #{UserProgress.expired.count}"
puts "  • Требований к должностям: #{PositionRequirement.count}"

puts "\n🔗 Доступ к матрице компетенций:"
puts "  URL: /competency_matrix"
puts "  Войдите как: admin@industrialprofi.com (password123)"
puts "\n"
