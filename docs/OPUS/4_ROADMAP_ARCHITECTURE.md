# 🏗️ Архитектура создания дорожных карт для Cytoscape

> Как организовать создание и редактирование дорожных карт профессий для MVP

# Импорт всех карт
rails roadmaps:import

# Валидация YAML
rails roadmaps:validate

# Список карт в БД
rails roadmaps:list

---

## 1. Обзор архитектуры

### Полная цепочка данных

```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│   YAML файл     │ ──► │   База данных   │ ──► │   Cytoscape     │ ──► │    Sidebar      │
│  (источник)     │     │   (хранение)    │     │   (визуализация)│     │   (детали)      │
└─────────────────┘     └─────────────────┘     └─────────────────┘     └─────────────────┘
   rails roadmaps:import     GraphBuilder           Клик на ноду         Turbo Frame
```

### Почему YAML — лучшее решение для MVP

| Критерий | YAML | Markdown | DSL (как Mermaid) | Визуальный редактор |
|----------|------|----------|-------------------|---------------------|
| **Сложность парсинга** | ✅ Нулевая, стандартная библиотека | ⚠️ Нужен кастомный парсер | ❌ Сложный парсер | ❌ Много кода |
| **Git-friendly** | ✅ Чёткие диффы | ✅ Да | ⚠️ Средне | ❌ Нет |
| **Вложенность** | ✅ Нативная | ❌ Сложно | ⚠️ Ограничена | ✅ Да |
| **Типизация** | ✅ Числа, булевы, массивы | ❌ Всё строки | ⚠️ Частично | ✅ Да |
| **Скорость добавления** | ✅ Быстро | ✅ Быстро | ⚠️ Средне | ⚠️ Зависит от UX |
| **Время разработки** | ✅ 1 день | ⚠️ 3-5 дней | ❌ 1-2 недели | ❌ 2-4 недели |

> 💡 **Вывод:** YAML даёт максимум функциональности при минимуме затрат на разработку.

---

## 2. Существующая инфраструктура приложения

Твоё приложение уже имеет:

| Компонент | Файл | Статус |
|-----------|------|--------|
| Graph Builder | `app/services/roadmaps/graph_builder.rb` | ✅ Готов |
| Контроллер | `app/controllers/roadmaps_controller.rb` | ✅ Готов |
| Preview action | `RoadmapsController#preview` | ✅ Готов |
| Sidebar partial | `app/views/roadmaps/_skill_preview.html.erb` | ✅ Готов |
| Модель Skill | `app/models/skill.rb` | ✅ Готова |
| Модель SkillDependency | `app/models/skill_dependency.rb` | ✅ Готова |
| YAML импортер | `app/services/roadmaps/yaml_importer.rb` | ❌ Нужно создать |
| Rake task | `lib/tasks/roadmaps.rake` | ❌ Нужно создать |
| Модель SkillResource | — | ❌ Нужно создать |

---

## 3. Как работает Sidebar через Turbo Frame

### Шаг 1: Пользователь кликает на навык в Cytoscape

```javascript
// app/javascript/controllers/roadmap_controller.js
this.cy.on('tap', 'node', (evt) => {
  const node = evt.target;
  if (node.data('type') !== 'skill') return;
  
  const skillId = node.data('skillId');
  
  // Загружаем содержимое sidebar через Turbo
  const sidebarFrame = document.querySelector('turbo-frame#sidebar');
  sidebarFrame.src = `/skills/${skillId}/preview`;
  
  // Показываем sidebar на мобильных
  document.getElementById('skill-sidebar').classList.remove('translate-x-full');
  document.getElementById('sidebar-backdrop')?.classList.remove('hidden');
});
```

### Шаг 2: Сервер возвращает HTML

```ruby
# app/controllers/roadmaps_controller.rb
def preview
  @skill = Skill.find(params[:id])
  @user_progress = Current.user&.user_progresses&.find_by(skill_id: @skill.id)
  
  # Загружаем ресурсы для sidebar
  @resources = @skill.skill_resources.ordered if @skill.respond_to?(:skill_resources)
  
  render partial: "skill_preview", locals: { 
    skill: @skill, 
    user_progress: @user_progress,
    resources: @resources
  }
end
```

### Шаг 3: Turbo Frame обновляет sidebar

```erb
<%# app/views/roadmaps/_skill_preview.html.erb %>
<turbo-frame id="sidebar">
  <!-- Заголовок -->
  <div class="px-4 py-4 bg-indigo-600">
    <h2 class="text-lg font-bold text-white"><%= skill.title %></h2>
  </div>
  
  <!-- Описание -->
  <div class="p-6">
    <p><%= skill.description %></p>
  </div>
  
  <!-- Ресурсы для изучения -->
  <% if resources&.any? %>
    <div class="px-6 pb-6">
      <h3 class="font-semibold text-sm text-gray-500 uppercase mb-3">
        💙 Документация для изучения
      </h3>
      <ul class="space-y-2">
        <% resources.each do |resource| %>
          <li class="flex items-center gap-2">
            <span class="px-2 py-0.5 text-xs font-medium rounded 
                         <%= resource_badge_class(resource.resource_type) %>">
              <%= resource.resource_type.titleize %>
            </span>
            <a href="<%= resource.url %>" target="_blank" 
               class="text-blue-600 hover:underline">
              <%= resource.title %>
            </a>
          </li>
        <% end %>
      </ul>
    </div>
  <% end %>
</turbo-frame>
```

### Почему это лучшее решение

| Преимущество | Описание |
|--------------|----------|
| **Lazy Loading** | Загружаем детали только при клике, не грузим всё сразу |
| **Быстрый отклик** | Turbo заменяет только sidebar, не перезагружает страницу |
| **SEO-friendly** | Контент доступен поисковикам через прямые ссылки |
| **Кэшируемость** | Можно кэшировать ответы на стороне сервера |
| **Минимум JS** | Не нужен сложный state management |

---

## 4. Структура YAML файла

### Полный пример

```yaml
# data/roadmaps/automation-engineer.yaml

meta:
  slug: automation-engineer
  title: Инженер по автоматизации (АСУ ТП)
  description: Дорожная карта развития инженера АСУ ТП от junior до senior уровня
  icon: cpu-chip
  color: "#10B981"
  version: "1.0"
  author: admin
  updated_at: 2026-01-13

categories:
  - id: basics
    title: Основы автоматизации
    color: "#3B82F6"
    position: 1
    
  - id: plc
    title: Программирование ПЛК
    color: "#10B981"
    position: 2
    
  - id: scada
    title: SCADA и HMI
    color: "#8B5CF6"
    position: 3

skills:
  - id: automation-basics
    title: Основы промышленной автоматизации
    category: basics
    difficulty: 1
    estimated_hours: 16
    description: Введение в мир АСУ ТП — датчики, исполнительные механизмы, контроллеры
    resources:
      - type: official
        title: ГОСТ 34.003-90 Автоматизированные системы. Термины и определения
        url: https://docs.cntd.ru/document/1200006979
      - type: video
        title: Что такое АСУ ТП — курс на YouTube
        url: https://youtube.com/...
      - type: article
        title: Введение в промышленную автоматизацию
        url: https://habr.com/...

  - id: sensors-actuators
    title: Датчики и исполнительные механизмы
    category: basics
    difficulty: 2
    estimated_hours: 24
    description: Типы датчиков (температурные, давления, уровня), устройство клапанов и приводов
    depends_on:
      - automation-basics
    resources:
      - type: official
        title: Каталог датчиков Emerson
        url: https://www.emerson.com/
      - type: video
        title: Принцип работы датчиков
        url: https://youtube.com/...

  - id: plc-basics
    title: Основы программирования ПЛК
    category: plc
    difficulty: 2
    estimated_hours: 40
    description: Языки МЭК 61131-3, циклы сканирования, адресация
    depends_on:
      - automation-basics
    resources:
      - type: official
        title: IEC 61131-3 Стандарт языков программирования ПЛК
        url: https://plcopen.org/iec-61131-3
      - type: video
        title: Курс программирования ПЛК с нуля
        url: https://youtube.com/...

  - id: ladder-logic
    title: Язык LAD (Ladder Diagram)
    category: plc
    difficulty: 2
    estimated_hours: 24
    description: Релейно-контактные схемы, таймеры, счётчики
    depends_on:
      - plc-basics
    resources:
      - type: official
        title: Siemens TIA Portal — документация по LAD
        url: https://support.industry.siemens.com/
      - type: video
        title: Ladder Logic за 30 минут
        url: https://youtube.com/...

  - id: structured-text
    title: Язык ST (Structured Text)
    category: plc
    difficulty: 3
    estimated_hours: 32
    description: Паскаль-подобный язык для сложной логики и математики
    depends_on:
      - plc-basics
    resources:
      - type: official
        title: Codesys — справочник по ST
        url: https://help.codesys.com/
      - type: article
        title: Structured Text — best practices
        url: https://plcprogrammer.dev/st

  - id: modbus
    title: Протокол Modbus RTU/TCP
    category: plc
    difficulty: 3
    estimated_hours: 16
    description: Промышленный протокол связи, регистры, функции чтения/записи
    depends_on:
      - plc-basics
      - sensors-actuators
    resources:
      - type: official
        title: Спецификация Modbus
        url: https://modbus.org/specs.php
      - type: video
        title: Modbus RTU — разбор протокола
        url: https://youtube.com/...

  - id: scada-basics
    title: Основы SCADA систем
    category: scada
    difficulty: 3
    estimated_hours: 32
    description: Архитектура SCADA, OPC, тренды, алармы
    depends_on:
      - modbus
    resources:
      - type: official
        title: OPC Foundation
        url: https://opcfoundation.org/
      - type: video
        title: Что такое SCADA — обзор систем
        url: https://youtube.com/...

  - id: hmi-design
    title: Проектирование HMI
    category: scada
    difficulty: 3
    estimated_hours: 24
    description: Принципы хорошего дизайна HMI, ISA-101 стандарт
    depends_on:
      - scada-basics
    resources:
      - type: official
        title: ISA-101 Human Machine Interfaces
        url: https://www.isa.org/isa101
      - type: article
        title: Принципы High Performance HMI
        url: https://www.controlglobal.com/
```

---

## 5. Структура папок

```
data/
└── roadmaps/
    ├── _schema.yaml                  # JSON Schema для валидации
    ├── automation-engineer.yaml      # Инженер АСУ ТП ✅ MVP
    ├── industrial-electrician.yaml   # Промышленный электрик (заглушка)
    ├── welder.yaml                   # Сварщик (заглушка)
    └── safety-engineer.yaml          # Специалист по ОТ (заглушка)
```

---

## 6. Что нужно реализовать

### Шаг 1: Создать модель SkillResource

```ruby
# db/migrate/xxx_create_skill_resources.rb
class CreateSkillResources < ActiveRecord::Migration[8.0]
  def change
    create_table :skill_resources do |t|
      t.references :skill, null: false, foreign_key: true
      t.string :resource_type, null: false  # official, video, article, course
      t.string :title, null: false
      t.string :url, null: false
      t.integer :position, default: 0
      t.timestamps
    end
  end
end
```

```ruby
# app/models/skill_resource.rb
class SkillResource < ApplicationRecord
  belongs_to :skill
  
  TYPES = %w[official video article course].freeze
  
  validates :resource_type, inclusion: { in: TYPES }
  validates :title, :url, presence: true
  
  scope :ordered, -> { order(:position) }
end
```

### Шаг 2: Создать YAML импортер

```ruby
# app/services/roadmaps/yaml_importer.rb
module Roadmaps
  class YamlImporter
    def initialize(file_path)
      @data = YAML.load_file(file_path, permitted_classes: [Date, Time, Symbol])
      @errors = []
    end

    def import!
      ActiveRecord::Base.transaction do
        roadmap = find_or_create_roadmap
        categories = create_categories(roadmap)
        skills = create_skills(roadmap, categories)
        create_dependencies(skills)
        create_resources(skills)
      end
      
      { success: @errors.empty?, errors: @errors }
    end

    private

    def find_or_create_roadmap
      Roadmap.find_or_initialize_by(slug: @data.dig('meta', 'slug')).tap do |r|
        r.title = @data.dig('meta', 'title')
        r.description = @data.dig('meta', 'description')
        r.save!
      end
    end

    def create_categories(roadmap)
      return {} unless @data['categories']
      
      @data['categories'].each_with_object({}) do |cat_data, hash|
        category = SkillCategory.find_or_initialize_by(slug: cat_data['id'])
        category.assign_attributes(
          name: cat_data['title'],
          color: cat_data['color'],
          position: cat_data['position'] || 0
        )
        category.save!
        hash[cat_data['id']] = category
      end
    end

    def create_skills(roadmap, categories)
      return {} unless @data['skills']
      
      @data['skills'].each_with_object({}) do |skill_data, hash|
        skill = Skill.find_or_initialize_by(key: skill_data['id'])
        skill.assign_attributes(
          title: skill_data['title'],
          description: skill_data['description'],
          difficulty: skill_data['difficulty'] || 3,
          estimated_hours: skill_data['estimated_hours'],
          roadmap_id: roadmap.id,
          skill_category: categories[skill_data['category']],
          category: skill_data['category'] # string field
        )
        skill.save!
        hash[skill_data['id']] = skill
      end
    end

    def create_dependencies(skills)
      @data['skills']&.each do |skill_data|
        next unless skill_data['depends_on']
        
        skill = skills[skill_data['id']]
        skill_data['depends_on'].each do |dep_id|
          from_skill = skills[dep_id]
          next unless from_skill
          
          SkillDependency.find_or_create_by!(
            from_skill: from_skill,
            to_skill: skill,
            kind: 'required'
          )
        end
      end
    end

    def create_resources(skills)
      @data['skills']&.each do |skill_data|
        next unless skill_data['resources']
        
        skill = skills[skill_data['id']]
        
        # Удаляем старые ресурсы
        skill.skill_resources.destroy_all if skill.respond_to?(:skill_resources)
        
        skill_data['resources'].each_with_index do |res, idx|
          SkillResource.create!(
            skill: skill,
            resource_type: res['type'],
            title: res['title'],
            url: res['url'],
            position: idx
          )
        end
      end
    end
  end
end
```

### Шаг 3: Создать Rake task

```ruby
# lib/tasks/roadmaps.rake
namespace :roadmaps do
  desc "Импорт всех дорожных карт из YAML файлов"
  task import: :environment do
    Dir.glob(Rails.root.join("data/roadmaps/*.yaml")).each do |file|
      next if File.basename(file).start_with?('_')
      
      puts "📥 Импортирую: #{File.basename(file)}"
      result = Roadmaps::YamlImporter.new(file).import!
      
      if result[:success]
        puts "   ✅ Успешно"
      else
        puts "   ❌ Ошибки: #{result[:errors].join(', ')}"
      end
    end
    puts "\n🎉 Импорт завершён!"
  end

  desc "Валидация YAML файлов"
  task validate: :environment do
    Dir.glob(Rails.root.join("data/roadmaps/*.yaml")).each do |file|
      next if File.basename(file).start_with?('_')
      
      begin
        YAML.load_file(file)
        puts "✅ #{File.basename(file)}"
      rescue => e
        puts "❌ #{File.basename(file)}: #{e.message}"
      end
    end
  end
end
```

---

## 7. Workflow редактирования

```bash
# 1. Редактируем YAML
code data/roadmaps/automation-engineer.yaml

# 2. Валидируем синтаксис
rails roadmaps:validate

# 3. Импортируем в БД
rails roadmaps:import

# 4. Проверяем в браузере
open http://localhost:3000/roadmaps/automation-engineer

# 5. Коммитим изменения
git add data/roadmaps/
git commit -m "Обновил карту Инженера АСУ ТП"
```

---

## 8. Резюме

| Компонент | Источник данных | Назначение |
|-----------|-----------------|------------|
| YAML файл | `data/roadmaps/*.yaml` | Хранение и редактирование |
| БД (skills, skill_resources) | PostgreSQL/SQLite | Runtime хранение |
| GraphBuilder | `app/services/roadmaps/graph_builder.rb` | JSON для Cytoscape |
| Turbo Frame | `GET /skills/:id/preview` | Lazy loading sidebar |

> 💡 **Принцип:** Дорожные карты = код. Git = система версий. YAML = язык описания.
