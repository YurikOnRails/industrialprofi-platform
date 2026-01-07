# 🎯 Roadmap для программиста ПЛК - Документация

## 📋 Описание проекта

Интерактивная дорожная карта для обучения программистов промышленных логических контроллеров (ПЛК). 

Проект построен на **Rails 8.1.1** с использованием **Hotwire (Turbo, Stimulus)** и **Tailwind CSS**.

---

## ✨ Возможности

- ✅ **Интерактивная SVG-карта** с визуализацией пути обучения
- ✅ **Turbo Frames** для динамической загрузки контента без перезагрузки страницы
- ✅ **LocalStorage** для отслеживания прогресса обучения
- ✅ **Rich Text Editor (ActionText)** для редактирования описаний навыков
- ✅ **Адаптивный дизайн** (работает на мобильных устройствах)
- ✅ **Админ-панель** для управления контентом
- ✅ **Dropdown меню** в навигации для быстрого доступа к картам

---

## 🗂️ Структура проекта

### **Модели**
- `SkillNode` — модель навыка с полями:
  - `key` (string, уникальный) — ключ для связи с SVG элементами
  - `title` (string) — название навыка
  - `content` (ActionText) — богатое описание с форматированием
  - `position_data` (JSON, опционально) — метаданные

### **Контроллеры**
1. **RoadmapsController** (`app/controllers/roadmaps_controller.rb`)
   - `index` — отображение главной страницы с картой
   - `show` — загрузка деталей навыка через Turbo Frame

2. **Admin::SkillNodesController** (`app/controllers/admin/skill_nodes_controller.rb`)
   - Полный CRUD для управления навыками
   - Требует аутентификацию

### **Views (Представления)**
- `app/views/roadmaps/index.html.erb` — главная страница с SVG картой
- `app/views/roadmaps/_skill_details.html.erb` — паршел для sidebar
- `app/views/roadmaps/_skill_not_found.html.erb` — заглушка для несуществующих навыков
- `app/views/admin/skill_nodes/*` — админ-панель

### **Stimulus контроллер**
- `app/javascript/controllers/roadmap_controller.js`:
  - Обработка кликов на SVG элементы
  - Открытие/закрытие sidebar
  - Сохранение прогресса в `localStorage`
  - Визуальная индикация изученных навыков (зеленый цвет)

---

## 🚀 Установка и запуск

### 1. Клонируйте репозиторий
```bash
git clone <repo-url>
cd industrialprofi-platform
```

### 2. Установите зависимости
```bash
bundle install
```

### 3. Настройте базу данных
```bash
rails db:migrate
rails db:seed  # Загрузит примеры навыков
```

### 4. Запустите сервер
```bash
rails server
```

Откройте браузер: **http://localhost:3000**

---

## 📖 Как использовать

### Для обычных пользователей:
1. Перейдите на страницу `/roadmap`
2. Кликните на любой блок SVG-карты
3. Справа откроется sidebar с описанием навыка
4. Нажмите **"Пометить как изученное"** — блок станет зеленым
5. Ваш прогресс сохраняется автоматически

### Для администраторов:
1. Войдите в систему
2. Перейдите в `/admin/skill_nodes`
3. Создавайте, редактируйте или удаляйте навыки
4. Используйте Rich Text Editor для форматирования описаний

---

## 🎨 Как добавить новый навык в SVG

1. **Откройте файл**: `app/views/roadmaps/index.html.erb`
2. **Найдите SVG блок** и добавьте новый элемент:

```html
<g id="node-YOUR_KEY" 
   transform="translate(X, Y)" 
   class="interactive-node" 
   data-action="click->roadmap#open" 
   data-roadmap-key-param="YOUR_KEY">
  <rect x="0" y="0" width="200" height="60" class="main-node-rect" />
  <text x="100" y="30" class="node-text">Ваш навык</text>
</g>
```

3. **Создайте запись в БД** через админку:
   - Key: `YOUR_KEY` (должен совпадать с `data-roadmap-key-param`)
   - Title: "Ваш навык"
   - Content: Описание навыка

---

## 🔧 Технологии

- **Backend**: Ruby on Rails 8.1.1
- **Database**: SQLite (можно заменить на PostgreSQL)
- **Frontend**: 
  - Hotwire (Turbo Drive, Turbo Frames)
  - Stimulus.js
  - Tailwind CSS (через CDN)
- **Rich Text**: ActionText (встроенный в Rails)
- **Иконки**: Heroicons (InlineSVG)

---

## 📝 Роуты

| Метод | Путь | Действие |
|-------|------|---------|
| GET | `/roadmap` | Главная страница roadmap |
| GET | `/roadmap/skills/:key` | Детали навыка (Turbo Frame) |
| GET | `/admin/skill_nodes` | Список навыков (админка) |
| GET | `/admin/skill_nodes/new` | Форма создания навыка |
| POST | `/admin/skill_nodes` | Создание навыка |
| GET | `/admin/skill_nodes/:id/edit` | Форма редактирования |
| PATCH | `/admin/skill_nodes/:id` | Обновление навыка |
| DELETE | `/admin/skill_nodes/:id` | Удаление навыка |

---

## 🎯 Roadmap проекта

### ✅ Реализовано
- Интерактивная SVG карта
- Система навыков с rich text
- Отслеживание прогресса
- Админ-панель

### 🚧 В планах
- **Несколько дорожных карт** (SCADA Инженер, Инженер ПНР)
- **Система тестов** для проверки знаний
- **Геймификация** (значки, достижения)
- **Экспорт прогресса в PDF**
- **Интеграция с LMS**

---

## 🤝 Участие в разработке

1. Форкните репозиторий
2. Создайте ветку: `git checkout -b feature/amazing-feature`
3. Коммитьте изменения: `git commit -m 'Add amazing feature'`
4. Пушьте в ветку: `git push origin feature/amazing-feature`
5. Откройте Pull Request

---

## 📄 Лицензия

MIT License

---

## 👨‍💻 Автор

Создано для **industrialPROFI.com** — платформы развития промышленных инженеров.

---

## 📞 Поддержка

Если у вас возникли вопросы:
- Откройте Issue на GitHub
- Напишите на support@industrialprofi.com

---

**Удачи в обучении! 🚀**
