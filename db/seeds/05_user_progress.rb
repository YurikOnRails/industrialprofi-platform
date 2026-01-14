# frozen_string_literal: true

# 05_user_progress.rb
# Тестовый прогресс по навыкам для всех пользователей
# Создаётся ПОСЛЕ импорта навыков из YAML

puts "  📊 Создание тестового прогресса по навыкам..."

# Получаем все роадмапы
automation_roadmap = Roadmap.find_by(slug: "automation-engineer")
electrician_roadmap = Roadmap.find_by(slug: "industrial-electrician")
welder_roadmap = Roadmap.find_by(slug: "welder")
safety_roadmap = Roadmap.find_by(slug: "safety-engineer")

# Получаем навыки по роадмапам
automation_skills = automation_roadmap ? Skill.where(roadmap_id: automation_roadmap.id) : Skill.none
electrician_skills = electrician_roadmap ? Skill.where(roadmap_id: electrician_roadmap.id) : Skill.none
welder_skills = welder_roadmap ? Skill.where(roadmap_id: welder_roadmap.id) : Skill.none
safety_skills = safety_roadmap ? Skill.where(roadmap_id: safety_roadmap.id) : Skill.none

# Получаем админов для верификации
admin = User.find_by(email_address: "admin@industrialprofi.com")

# Хелпер для создания прогресса
def create_progress(user:, skill:, status:, level:, verified_by: nil, days_ago: 0)
  progress = UserProgress.find_or_initialize_by(user: user, skill: skill)
  
  progress.assign_attributes(
    status: status,
    competency_level: level,
    completed_at: status.in?([:submitted, :completed]) ? days_ago.days.ago : nil,
    verified_at: verified_by ? (days_ago - 7).days.ago : nil,
    verified_by: verified_by&.id
  )
  
  progress.save!
  progress
end

# ========================================
# ИНЖЕНЕРЫ АСУ ТП — прогресс по автоматизации
# ========================================

puts "\n  🤖 Прогресс по АСУ ТП..."

# Находим инженеров АСУ ТП (по email доменам)
asu_engineers = User.where("email_address LIKE ? OR email_address LIKE ?", 
                           "%@promavtomatika.ru", "%@neftegaz.ru")

asu_engineers.find_each do |user|
  next if automation_skills.empty?
  
  # Случайный набор навыков с разным прогрессом
  skills_sample = automation_skills.sample(rand(5..12))
  
  skills_sample.each_with_index do |skill, idx|
    case idx % 5
    when 0
      create_progress(user: user, skill: skill, status: :completed, level: rand(3..5), 
                     verified_by: admin, days_ago: rand(30..180))
    when 1
      create_progress(user: user, skill: skill, status: :completed, level: rand(2..4),
                     verified_by: admin, days_ago: rand(60..300))
    when 2
      create_progress(user: user, skill: skill, status: :submitted, level: rand(1..3),
                     days_ago: rand(1..14))
    when 3
      create_progress(user: user, skill: skill, status: :in_progress, level: rand(0..2))
    when 4
      create_progress(user: user, skill: skill, status: :not_started, level: 0)
    end
  end
  
  puts "     ✅ #{user.full_name} — #{skills_sample.count} навыков"
end

# ========================================
# ЭЛЕКТРИКИ — прогресс по электротехнике
# ========================================

puts "\n  ⚡ Прогресс по электротехнике..."

# Находим электриков
electricians = User.where("email_address LIKE ? OR email_address LIKE ?",
                          "%@zavodenergo.ru", "%@uralelectro.ru")

electricians.find_each do |user|
  next if electrician_skills.empty?
  
  skills_sample = electrician_skills.sample(rand(4..10))
  
  skills_sample.each_with_index do |skill, idx|
    case idx % 4
    when 0
      create_progress(user: user, skill: skill, status: :completed, level: rand(3..5),
                     verified_by: admin, days_ago: rand(30..365))
    when 1
      create_progress(user: user, skill: skill, status: :completed, level: rand(2..4),
                     verified_by: admin, days_ago: rand(60..180))
    when 2
      create_progress(user: user, skill: skill, status: :in_progress, level: rand(1..2))
    when 3
      create_progress(user: user, skill: skill, status: :not_started, level: 0)
    end
  end
  
  puts "     ✅ #{user.full_name} — #{skills_sample.count} навыков"
end

# ========================================
# СВАРЩИКИ — прогресс по сварке
# ========================================

puts "\n  🔥 Прогресс по сварке..."

# Находим сварщиков (по описанию в seed)
welders = User.where("email_address LIKE ?", "%@sibmash.ru")
              .or(User.where("email_address LIKE ?", "%@zavodenergo.ru"))
              .or(User.where("email_address LIKE ?", "%@neftegaz.ru"))

welders.limit(5).find_each do |user|
  next if welder_skills.empty?
  
  skills_sample = welder_skills.sample(rand(3..8))
  
  skills_sample.each_with_index do |skill, idx|
    case idx % 4
    when 0
      create_progress(user: user, skill: skill, status: :completed, level: rand(3..5),
                     verified_by: admin, days_ago: rand(30..365))
    when 1
      create_progress(user: user, skill: skill, status: :completed, level: rand(2..4),
                     verified_by: admin, days_ago: rand(60..180))
    when 2
      create_progress(user: user, skill: skill, status: :submitted, level: rand(1..3),
                     days_ago: rand(1..7))
    when 3
      create_progress(user: user, skill: skill, status: :in_progress, level: rand(0..2))
    end
  end
  
  puts "     ✅ #{user.full_name} — #{skills_sample.count} навыков"
end

# ========================================
# СПЕЦИАЛИСТЫ ОТ — прогресс по охране труда
# ========================================

puts "\n  🛡️ Прогресс по охране труда..."

# Будем добавлять прогресс ОТ разным пользователям
all_users = User.all.sample(15)

all_users.each do |user|
  next if safety_skills.empty?
  
  # Берём 2-5 навыков ОТ для каждого
  skills_sample = safety_skills.sample(rand(2..5))
  
  skills_sample.each_with_index do |skill, idx|
    case idx % 3
    when 0
      create_progress(user: user, skill: skill, status: :completed, level: rand(2..4),
                     verified_by: admin, days_ago: rand(30..365))
    when 1
      create_progress(user: user, skill: skill, status: :submitted, level: rand(1..2),
                     days_ago: rand(1..14))
    when 2
      create_progress(user: user, skill: skill, status: :not_started, level: 0)
    end
  end
  
  puts "     ✅ #{user.full_name} — #{skills_sample.count} навыков ОТ"
end

puts "\n  📊 Итого записей прогресса: #{UserProgress.count}"
