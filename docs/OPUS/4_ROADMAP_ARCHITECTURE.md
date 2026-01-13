# 🏗️ Архитектура создания дорожных карт для Cytoscape

> Как организовать создание и редактирование дорожных карт профессий для MVP

---

## 1. Честный ответ: какой подход лучше?

### Сравнение подходов

| Подход | Плюсы | Минусы | Для MVP? |
|--------|-------|--------|----------|
| **YAML/JSON файлы** | Просто парсить, чёткая структура | Нужен редактор, не так читаемо | ✅ Рекомендую |
| **Markdown + frontmatter** | Читаемо, привычно | Сложнее парсить зависимости | ⚠️ Возможно |
| **DSL как Mermaid** | Компактно, элегантно | Нужно писать парсер | ❌ Overkill для MVP |
| **Визуальный редактор** | Удобно для не-разработчиков | Сложно разработать | ❌ После MVP |
| **Админка (Avo/Rails Admin)** | Быстро добавить | Неудобно для графов | ✅ Как дополнение |

### Моя рекомендация для MVP

**YAML файлы + Rake task для импорта**

**Почему:**
1. Легко редактировать в любом редакторе
2. Git-friendly (видны диффы при изменениях)
3. Чёткая структура, легко валидировать
4. Не нужно писать свой парсер
5. Можно конвертировать в JSON для Cytoscape напрямую

---

## 2. Рекомендуемая структура YAML

### Файл дорожной карты

```yaml
# data/roadmaps/industrial-electrician.yaml

meta:
  slug: industrial-electrician
  title: Промышленный электрик
  description: Дорожная карта развития промышленного электрика от новичка до эксперта
  icon: bolt
  color: "#3B82F6"  # blue-500
  version: "1.0"
  author: admin
  updated_at: 2026-01-13

categories:
  - id: basics
    title: Основы электротехники
    color: "#10B981"  # emerald-500
    position: 1
    
  - id: safety
    title: Электробезопасность
    color: "#EF4444"  # red-500
    position: 2
    
  - id: practice
    title: Практические навыки
    color: "#8B5CF6"  # violet-500
    position: 3

skills:
  # === ОСНОВЫ ===
  - id: ohms-law
    title: Закон Ома
    category: basics
    difficulty: 1
    description: Базовый закон электротехники — связь напряжения, тока и сопротивления
    is_permit: false
    resources:
      - type: official
        title: Учебник по электротехнике
        url: https://example.com/textbook
      - type: video
        title: Закон Ома за 10 минут
        url: https://youtube.com/watch?v=xxx
        
  - id: circuit-reading
    title: Чтение электрических схем
    category: basics
    difficulty: 2
    description: Умение читать принципиальные и монтажные схемы
    depends_on:
      - ohms-law  # Требует знания закона Ома
    resources:
      - type: official
        title: ГОСТ 2.702-2011 Правила выполнения схем
        url: https://docs.cntd.ru/document/1200086241
        
  - id: multimeter
    title: Работа с мультиметром
    category: basics
    difficulty: 1
    description: Измерение напряжения, тока, сопротивления
    depends_on:
      - ohms-law
    resources:
      - type: video
        title: Как пользоваться мультиметром
        url: https://youtube.com/watch?v=yyy
        
  # === ЭЛЕКТРОБЕЗОПАСНОСТЬ ===
  - id: safety-group-2
    title: Группа электробезопасности II
    category: safety
    difficulty: 2
    description: Допуск для работы с электроустановками под присмотром
    is_permit: true
    permit_duration_months: 12
    depends_on:
      - ohms-law
      - circuit-reading
    resources:
      - type: official
        title: Правила по охране труда при эксплуатации электроустановок
        url: https://docs.cntd.ru/document/573264229
        
  - id: safety-group-3
    title: Группа электробезопасности III
    category: safety
    difficulty: 3
    description: Допуск для самостоятельной работы с электроустановками до 1000В
    is_permit: true
    permit_duration_months: 12
    depends_on:
      - safety-group-2
    resources:
      - type: official
        title: ПУЭ — Правила устройства электроустановок
        url: https://docs.cntd.ru/document/1200030216
        
  # === ПРАКТИКА ===
  - id: cable-routing
    title: Прокладка кабельных трасс
    category: practice
    difficulty: 3
    description: Монтаж кабельных лотков, труб, гофры
    depends_on:
      - circuit-reading
      - safety-group-2
    resources:
      - type: video
        title: Монтаж кабельных лотков
        url: https://youtube.com/watch?v=zzz

# Граф зависимостей генерируется автоматически из depends_on
```

---

## 3. Структура папок

```
data/
└── roadmaps/
    ├── industrial-electrician.yaml   # Промышленный электрик
    ├── welder.yaml                   # Сварщик
    ├── safety-engineer.yaml          # Специалист по ОТ
    ├── automation-engineer.yaml      # Инженер АСУ ТП
    └── _schema.yaml                  # JSON Schema для валидации
```

---

## 4. Импортер YAML → База данных

```ruby
# app/services/roadmaps/yaml_importer.rb
class Roadmaps::YamlImporter
  def initialize(file_path)
    @data = YAML.load_file(file_path, permitted_classes: [Date, Time])
  end

  def import!
    ActiveRecord::Base.transaction do
      roadmap = create_or_update_roadmap
      categories = create_categories(roadmap)
      skills = create_skills(roadmap, categories)
      create_dependencies(skills)
      create_resources(skills)
    end
  end

  private

  def create_or_update_roadmap
    Roadmap.find_or_initialize_by(slug: @data['meta']['slug']).tap do |r|
      r.title = @data['meta']['title']
      r.description = @data['meta']['description']
      r.save!
    end
  end

  def create_skills(roadmap, categories)
    @data['skills'].each_with_object({}) do |skill_data, hash|
      skill = Skill.find_or_initialize_by(key: skill_data['id'], roadmap: roadmap)
      skill.assign_attributes(
        title: skill_data['title'],
        description: skill_data['description'],
        difficulty: skill_data['difficulty'],
        skill_category: categories[skill_data['category']],
        is_permit: skill_data['is_permit'] || false,
        permit_duration_months: skill_data['permit_duration_months']
      )
      skill.save!
      hash[skill_data['id']] = skill
    end
  end

  def create_dependencies(skills)
    @data['skills'].each do |skill_data|
      next unless skill_data['depends_on']
      
      skill = skills[skill_data['id']]
      skill_data['depends_on'].each do |dep_id|
        SkillDependency.find_or_create_by!(
          from_skill: skills[dep_id],
          to_skill: skill,
          kind: 'required'
        )
      end
    end
  end
end
```

---

## 5. Rake task для импорта

```ruby
# lib/tasks/roadmaps.rake
namespace :roadmaps do
  desc "Импорт всех дорожных карт из YAML файлов"
  task import: :environment do
    Dir.glob(Rails.root.join("data/roadmaps/*.yaml")).each do |file|
      next if File.basename(file).start_with?('_')  # Пропускаем _schema.yaml
      
      puts "📥 Импортирую: #{File.basename(file)}"
      Roadmaps::YamlImporter.new(file).import!
      puts "   ✅ Готово"
    end
    puts "\n🎉 Все дорожные карты импортированы!"
  end

  desc "Экспорт дорожной карты в YAML"
  task :export, [:slug] => :environment do |t, args|
    roadmap = Roadmap.find_by!(slug: args[:slug])
    puts Roadmaps::YamlExporter.new(roadmap).to_yaml
  end

  desc "Валидация YAML файлов"
  task validate: :environment do
    schema = YAML.load_file(Rails.root.join("data/roadmaps/_schema.yaml"))
    # Валидация по JSON Schema
  end
end
```

**Использование:**
```bash
# Импортировать все карты
rails roadmaps:import

# После редактирования YAML — переимпортировать
rails roadmaps:import
```

---

## 6. Генерация JSON для Cytoscape

```ruby
# app/services/roadmaps/graph_builder.rb
class Roadmaps::GraphBuilder
  def initialize(roadmap, current_user = nil)
    @roadmap = roadmap
    @user = current_user
    @user_progress = load_user_progress
  end

  def to_cytoscape_json
    {
      nodes: build_nodes,
      edges: build_edges
    }
  end

  private

  def build_nodes
    @roadmap.skills.includes(:skill_category).map do |skill|
      {
        data: {
          id: skill.key,
          label: skill.title,
          category: skill.skill_category&.slug,
          categoryColor: skill.skill_category&.color,
          difficulty: skill.difficulty,
          isPermit: skill.is_permit,
          status: @user_progress[skill.id]&.status || 'not_started',
          level: @user_progress[skill.id]&.competency_level || 0
        }
      }
    end
  end

  def build_edges
    SkillDependency.for_roadmap(@roadmap).map do |dep|
      {
        data: {
          id: "#{dep.from_skill.key}-#{dep.to_skill.key}",
          source: dep.from_skill.key,
          target: dep.to_skill.key,
          kind: dep.kind
        }
      }
    end
  end

  def load_user_progress
    return {} unless @user
    @user.user_progresses
         .where(skill: @roadmap.skills)
         .index_by(&:skill_id)
  end
end
```

---

## 7. Альтернатива: DSL как Mermaid (для будущего)

Если в будущем захочешь более компактный формат:

```
# Пример DSL (НЕ рекомендую для MVP)
roadmap "Промышленный электрик" {
  category "Основы" {
    skill "ohms-law" "Закон Ома" [difficulty: 1]
    skill "circuit-reading" "Чтение схем" [difficulty: 2] -> ohms-law
    skill "multimeter" "Мультиметр" [difficulty: 1] -> ohms-law
  }
  
  category "Безопасность" {
    skill "safety-2" "Группа II" [permit, duration: 12] -> ohms-law, circuit-reading
    skill "safety-3" "Группа III" [permit, duration: 12] -> safety-2
  }
}
```

**Почему НЕ рекомендую для MVP:**
- Нужно писать парсер (Treetop, Parslet или вручную)
- Сложнее отлаживать ошибки синтаксиса
- YAML уже решает задачу хорошо

---

## 8. Workflow редактирования для MVP

```
1. Открыть data/roadmaps/industrial-electrician.yaml в VS Code
2. Отредактировать навыки, зависимости, ресурсы
3. Запустить: rails roadmaps:import
4. Проверить на http://localhost:3000/roadmaps/industrial-electrician
5. Закоммитить изменения в Git
```

---

## 9. Визуальный редактор (после MVP)

Когда появятся клиенты, которые хотят **свои карты**, можно добавить:

1. **Avo/Rails Admin** — для редактирования отдельных навыков
2. **Cytoscape Editor Mode** — drag-and-drop в браузере
3. **Экспорт в YAML** — для бэкапа и Git

Но для MVP — **YAML файлы достаточно**.

---

## 10. Резюме

| Что | Как |
|-----|-----|
| Формат хранения | YAML файлы в `data/roadmaps/` |
| Импорт в БД | `rails roadmaps:import` |
| Редактирование | VS Code + Git |
| JSON для Cytoscape | `Roadmaps::GraphBuilder` |
| Валидация | JSON Schema (опционально) |

> 💡 **Принцип:** Пиши карты как код. Git — твоя система версий. YAML — твой язык.
