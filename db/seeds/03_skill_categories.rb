# frozen_string_literal: true

# 03_skill_categories.rb
# Категории навыков: Допуски (is_certificate: true) и Компетенции (is_certificate: false)

puts "  📂 Создание категорий навыков..."

# ========================================
# ДОПУСКИ (обязательные сертификаты)
# Модуль "Учёт допусков" для главного инженера и службы ОТ
# ========================================
permit_categories = [
  {
    name: "Электробезопасность",
    slug: "electrical-safety",
    icon: "⚡",
    color: "#EF4444",     # red
    position: 1,
    is_certificate: true
  },
  {
    name: "Промышленная безопасность",
    slug: "industrial-safety",
    icon: "🛡️",
    color: "#F59E0B",     # amber
    position: 2,
    is_certificate: true
  },
  {
    name: "Охрана труда",
    slug: "labor-safety",
    icon: "🦺",
    color: "#10B981",     # emerald
    position: 3,
    is_certificate: true
  },
  {
    name: "Пожарная безопасность",
    slug: "fire-safety",
    icon: "🔥",
    color: "#DC2626",     # red-600
    position: 4,
    is_certificate: true
  }
]

# ========================================
# КОМПЕТЕНЦИИ (технические навыки)
# Модуль "Матрица компетенций" для HR и руководителей отделов
# ========================================
competency_categories = [
  {
    name: "Программирование ПЛК",
    slug: "plc-programming",
    icon: "💻",
    color: "#3B82F6",     # blue
    position: 10,
    is_certificate: false
  },
  {
    name: "SCADA системы",
    slug: "scada",
    icon: "📊",
    color: "#8B5CF6",     # violet
    position: 11,
    is_certificate: false
  },
  {
    name: "Промышленные сети",
    slug: "industrial-networks",
    icon: "🌐",
    color: "#06B6D4",     # cyan
    position: 12,
    is_certificate: false
  },
  {
    name: "Электротехника",
    slug: "electrical-engineering",
    icon: "🔌",
    color: "#F97316",     # orange
    position: 13,
    is_certificate: false
  },
  {
    name: "КИПиА",
    slug: "instrumentation",
    icon: "🎛️",
    color: "#14B8A6",     # teal
    position: 14,
    is_certificate: false
  }
]

all_categories = permit_categories + competency_categories

all_categories.each do |cat_data|
  category = SkillCategory.find_or_initialize_by(slug: cat_data[:slug])
  category.assign_attributes(cat_data)

  if category.save
    type_label = cat_data[:is_certificate] ? "допуск" : "компетенция"
    puts "     ✅ #{category.name} (#{type_label})"
  else
    puts "     ❌ #{cat_data[:name]}: #{category.errors.full_messages.join(', ')}"
  end
end
