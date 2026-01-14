# frozen_string_literal: true

# 06_certificates.rb
# Создание допусков (сертификатов) с разными сроками действия
# Демонстрирует модуль "Учёт допусков" для главного инженера и службы ОТ

puts "  📜 Создание допусков (сертификатов)..."

# Находим навыки, которые являются допусками (is_permit: true в YAML)
# Ищем по ключевым словам и категориям
permit_skills = Skill.where("title LIKE ? OR title LIKE ? OR title LIKE ? OR title LIKE ? OR title LIKE ?",
                            "%группа%", "%НАКС%", "%СОУТ%", "%первой помощи%", "%пожарн%")

if permit_skills.empty?
  puts "     ⚠️  Навыки-допуски не найдены. Ищем по категориям..."
  # Альтернативный поиск — берём первые навыки из safety категорий
  permit_skills = Skill.where(category: %w[safety naks certifications])
end

if permit_skills.empty?
  puts "     ❌ Навыки для допусков не найдены. Пропускаем создание сертификатов."
  return
end

puts "     📋 Найдено #{permit_skills.count} навыков-допусков"

# Получаем админа для верификации
admin = User.find_by(email_address: "admin@industrialprofi.com")

# Генераторы для сертификатов
def generate_certificate_number(prefix = "СРТ")
  "#{prefix}-#{rand(1000..9999)}-#{Date.current.year}"
end

# Хелпер для создания допуска
def create_certificate(user:, skill:, expiry_date:, verified_by:, status: :completed)
  progress = UserProgress.find_or_initialize_by(user: user, skill: skill)
  
  progress.assign_attributes(
    status: status,
    competency_level: rand(3..5),
    certificate_number: generate_certificate_number,
    certificate_expiry_date: expiry_date,
    verified_at: 1.month.ago,
    verified_by: verified_by&.id
  )
  
  progress.save!
  progress
end

# ========================================
# ЭЛЕКТРИКИ — группы допуска
# ========================================

puts "\n  ⚡ Допуски по электробезопасности..."

# Находим навыки групп допуска
safety_group_skills = Skill.where("title LIKE ?", "%руппа%")

# Находим электриков по организациям
electrician_orgs = Organization.where("name LIKE ? OR name LIKE ?", "%Энерго%", "%Электро%")
electricians = User.joins(:memberships)
                   .where(memberships: { organization_id: electrician_orgs.pluck(:id) })
                   .distinct

electricians.find_each do |user|
  # Каждому электрику — 1-3 допуска с разными сроками
  skills_to_use = safety_group_skills.present? ? safety_group_skills.sample(rand(1..3)) : permit_skills.sample(2)
  
  skills_to_use.each_with_index do |skill, idx|
    # Создаём допуски с разными сроками:
    # - Действующий (истекает через 6+ месяцев)
    # - Скоро истекает (в ближайшие 30 дней)
    # - Просроченный
    case idx % 3
    when 0
      # Действующий допуск
      expiry = Date.current + rand(180..365).days
      create_certificate(user: user, skill: skill, expiry_date: expiry, verified_by: admin)
      puts "     ✅ #{user.full_name} — #{skill.title} (действует до #{expiry})"
    when 1
      # Скоро истекает
      expiry = Date.current + rand(5..25).days
      create_certificate(user: user, skill: skill, expiry_date: expiry, verified_by: admin)
      puts "     ⚠️  #{user.full_name} — #{skill.title} (истекает #{expiry})"
    when 2
      # Просроченный
      expiry = Date.current - rand(10..90).days
      create_certificate(user: user, skill: skill, expiry_date: expiry, verified_by: admin)
      puts "     ❌ #{user.full_name} — #{skill.title} (ПРОСРОЧЕН #{expiry})"
    end
  end
end

# ========================================
# СВАРЩИКИ — НАКС
# ========================================

puts "\n  🔥 Допуски НАКС..."

naks_skills = Skill.where("title LIKE ?", "%НАКС%")

# Находим пользователей из организаций со сварщиками
welder_orgs = Organization.where("name LIKE ? OR name LIKE ?", "%Маш%", "%Газ%")
welders = User.joins(:memberships)
              .where(memberships: { organization_id: welder_orgs.pluck(:id) })
              .limit(5)

welders.find_each do |user|
  skills_to_use = naks_skills.present? ? naks_skills.sample(rand(1..2)) : permit_skills.sample(1)
  
  skills_to_use.each_with_index do |skill, idx|
    case idx % 3
    when 0
      expiry = Date.current + rand(300..700).days  # НАКС на 2 года
      create_certificate(user: user, skill: skill, expiry_date: expiry, verified_by: admin)
      puts "     ✅ #{user.full_name} — #{skill.title} (до #{expiry})"
    when 1
      expiry = Date.current + rand(10..45).days
      create_certificate(user: user, skill: skill, expiry_date: expiry, verified_by: admin)
      puts "     ⚠️  #{user.full_name} — #{skill.title} (истекает #{expiry})"
    when 2
      expiry = Date.current - rand(30..180).days
      create_certificate(user: user, skill: skill, expiry_date: expiry, verified_by: admin)
      puts "     ❌ #{user.full_name} — #{skill.title} (ПРОСРОЧЕН)"
    end
  end
end

# ========================================
# ВСЕ — Охрана труда и первая помощь
# ========================================

puts "\n  🛡️ Допуски по охране труда..."

ot_skills = Skill.where("title LIKE ? OR title LIKE ? OR title LIKE ?", 
                        "%охран%труда%", "%первой помощи%", "%пожарн%")

# Выбираем случайных пользователей
random_users = User.all.sample(12)

random_users.each do |user|
  skills_to_use = ot_skills.present? ? ot_skills.sample(rand(1..3)) : permit_skills.sample(2)
  
  skills_to_use.each_with_index do |skill, idx|
    case idx % 4
    when 0
      expiry = Date.current + rand(365..1000).days  # ОТ на 3 года
      create_certificate(user: user, skill: skill, expiry_date: expiry, verified_by: admin)
      puts "     ✅ #{user.full_name} — #{skill.title&.truncate(40)}"
    when 1
      expiry = Date.current + rand(180..365).days
      create_certificate(user: user, skill: skill, expiry_date: expiry, verified_by: admin)
      puts "     ✅ #{user.full_name} — #{skill.title&.truncate(40)}"
    when 2
      expiry = Date.current + rand(7..30).days
      create_certificate(user: user, skill: skill, expiry_date: expiry, verified_by: admin)
      puts "     ⚠️  #{user.full_name} — #{skill.title&.truncate(40)} (скоро!)"
    when 3
      expiry = Date.current - rand(5..60).days
      create_certificate(user: user, skill: skill, expiry_date: expiry, verified_by: admin)
      puts "     ❌ #{user.full_name} — #{skill.title&.truncate(40)} (просрочен)"
    end
  end
end

# ========================================
# СТАТИСТИКА ДОПУСКОВ
# ========================================

puts "\n  📊 Статистика допусков:"

total_certificates = UserProgress.where.not(certificate_expiry_date: nil).count
expired = UserProgress.where("certificate_expiry_date < ?", Date.current).count
expiring_soon = UserProgress.where("certificate_expiry_date BETWEEN ? AND ?", 
                                    Date.current, 30.days.from_now).count
valid = UserProgress.where("certificate_expiry_date > ?", 30.days.from_now).count

puts "     • Всего допусков: #{total_certificates}"
puts "     • ✅ Действующих: #{valid}"
puts "     • ⚠️  Истекают скоро: #{expiring_soon}"
puts "     • ❌ Просроченных: #{expired}"
