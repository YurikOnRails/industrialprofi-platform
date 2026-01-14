# 🏭 IndustrialPROFI

> B2B-платформа управления квалификацией персонала для промышленных предприятий

[![Ruby](https://img.shields.io/badge/Ruby-3.3-red)](https://www.ruby-lang.org/)
[![Rails](https://img.shields.io/badge/Rails-8.1.1-red)](https://rubyonrails.org/)
[![SQLite](https://img.shields.io/badge/SQLite-3-blue)](https://www.sqlite.org/)
[![Hotwire](https://img.shields.io/badge/Hotwire-Turbo+Stimulus-yellow)](https://hotwired.dev/)

---

### Тестовые учётные данные из seed

Суперадмин: 
admin@industrialprofi.com
 / password
Руководитель: 
manager@demo.ru
 / password
Инженер: 
engineer@demo.ru
 / password


## 🎯 Что это?

Платформа с двумя ключевыми модулями:

| Модуль | Назначение | Для кого |
|--------|------------|----------|
| **📊 Матрица компетенций** | Интерактивные дорожные карты профессий, оценка навыков | HR, руководители |
| **📋 Учёт допусков** | Контроль сроков действия сертификатов и допусков | Главный инженер, ОТ |

---

## 🛠 Технический стек

### Ядро (Rails Way)

| Технология | Версия | Назначение |
|------------|--------|------------|
| **Ruby** | 3.3.8 | Язык программирования |
| **Ruby on Rails** | 8.1.1 | Веб-фреймворк |
| **SQLite** | 3+ | База данных (On-Premise ready) |
| **Hotwire** | — | SPA-like UI без JS-фреймворков |
| ├ Turbo | — | Быстрая навигация, Turbo Frames |
| └ Stimulus | — | Минимальный JavaScript |

### Встроенные инструменты Rails

| Компонент | Назначение |
|-----------|------------|
| **Propshaft** | Asset pipeline |
| **Importmap** | ES modules без сборки |
| **Solid Queue** | Фоновые задачи |
| **Solid Cache** | Кэширование |
| **Solid Cable** | WebSockets |
| **Action Mailer** | Email уведомления |
| **Active Storage** | Загрузка файлов |

### Дополнительные гемы

| Гем | Назначение |
|-----|------------|
| **Avo** | Админ-панель |
| **Ransack** | Поиск и фильтрация |
| **Heroicon** | SVG иконки |
| **FFaker** | Генерация тестовых данных |
| **Kamal** | Деплой (Docker + SSH) |
| **Brakeman** | Security audit |

### Frontend

| Технология | Назначение |
|------------|------------|
| **Cytoscape.js** | Интерактивные графы дорожных карт |
| **Dagre** | Layout алгоритм для графов |

---

## 📊 Схема базы данных

```mermaid
erDiagram
    Organization ||--o{ Membership : has
    Organization ||--o{ Position : has
    Organization ||--o{ PositionRequirement : has
    Organization ||--o{ SkillCustomization : has
    
    User ||--o{ Membership : has
    User ||--o{ UserProgress : tracks
    User ||--o{ Session : has
    User }o--|| Position : assigned_to
    
    Membership }o--|| Organization : belongs_to
    Membership }o--|| User : belongs_to
    
    Roadmap ||--o{ Skill : contains
    Roadmap ||--o{ Topic : has
    
    Skill ||--o{ UserProgress : tracked_by
    Skill ||--o{ SkillDependency : depends_on
    Skill }o--|| SkillCategory : belongs_to
    Skill }o--|| Roadmap : belongs_to
    
    SkillCategory ||--o{ Skill : contains
    
    Position ||--o{ PositionRequirement : requires
    PositionRequirement }o--|| Skill : requires
    
    UserProgress }o--|| User : belongs_to
    UserProgress }o--|| Skill : for_skill
```

### Основные таблицы

| Таблица | Описание | Ключевые поля |
|---------|----------|---------------|
| `users` | Пользователи | email, password, first_name, last_name |
| `organizations` | Компании | name, inn, tier, paid_until |
| `memberships` | Связь пользователь ↔ организация | role (admin/member) |
| `roadmaps` | Дорожные карты профессий | title, slug, description |
| `skills` | Навыки | title, key, difficulty, resources (JSON) |
| `skill_categories` | Категории | name, is_certificate, color |
| `user_progresses` | Прогресс + Допуски | status, competency_level, certificate_* |

---

## 🚀 Быстрый старт

```bash
# Клонирование
git clone https://github.com/yourname/industrialprofi-platform.git
cd industrialprofi-platform

# Установка зависимостей
bundle install

# Создание БД и загрузка тестовых данных
bin/rails db:create db:migrate db:seed

# Запуск сервера
bin/rails server
```

### Тестовые учётные данные

| Роль | Email | Пароль |
|------|-------|--------|
| Суперадмин | admin@industrialprofi.com | password |
| Руководитель | manager@demo.ru | password |
| Инженер | engineer@demo.ru | password |

---

## 📁 Структура проекта

```
app/
├── controllers/
│   ├── competency_matrices_controller.rb  # Матрица компетенций
│   ├── dashboards_controller.rb           # Личный кабинет
│   ├── roadmaps_controller.rb             # Дорожные карты
│   └── my/
│       └── permits_controller.rb          # Мои допуски
├── jobs/
│   └── check_expiring_permits_job.rb      # Фоновая проверка
├── mailers/
│   └── notification_mailer.rb             # Email уведомления
├── models/
│   ├── user.rb
│   ├── organization.rb
│   ├── skill.rb
│   └── user_progress.rb
└── services/
    └── roadmaps/
        ├── graph_builder.rb               # JSON для Cytoscape
        └── yaml_importer.rb               # Импорт из YAML

data/
└── roadmaps/                              # YAML дорожные карты
    ├── automation-engineer.yaml
    ├── industrial-electrician.yaml
    └── ...

docs/
└── OPUS/                                  # Документация проекта
    ├── 1_MAIN_APP_IDEA.md
    ├── 8_USER_FLOWS.md
    ├── 9_GLOSSARY.md
    └── 10_USER_STORIES.md
```

---

## 📖 Документация

| Документ | Описание |
|----------|----------|
| [1_MAIN_APP_IDEA.md](docs/OPUS/1_MAIN_APP_IDEA.md) | Основная идея MVP |
| [8_USER_FLOWS.md](docs/OPUS/8_USER_FLOWS.md) | Use Cases для всех ролей |
| [9_GLOSSARY.md](docs/OPUS/9_GLOSSARY.md) | Словарь проекта |
| [10_USER_STORIES.md](docs/OPUS/10_USER_STORIES.md) | Бэклог задач |

---

## 🔧 Полезные команды

```bash
# Импорт дорожных карт из YAML
bin/rails roadmaps:import

# Проверка безопасности
bundle exec brakeman

# Консоль Rails
bin/rails console

# Запуск фоновых задач (Solid Queue)
bin/rails solid_queue:start
```

---

## 📄 Лицензия

Proprietary. © 2026 IndustrialPROFI
