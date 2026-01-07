# 📋 Спецификация UI/UX для industrialPROFI

## Обзор системы

Платформа для управления компетенциями промышленных инженеров с 3 типами пользователей:
1. **Admin (Менеджер)** — управляет командой, видит матрицу навыков
2. **Member (Инженер)** — учится, отмечает прогресс, получает задания
3. **Free Agent (Студент)** — учится самостоятельно, ограниченный функционал

---

## 🎯 1. РОЛЬ: Администратор компании (Admin)

**Персона:** Начальник отдела АСУТП, Главный инженер  
**URL:** `/dashboard` или `/organization/:id/team`

### 1.1. Главный дашборд — Матрица компетенций

#### Внешний вид:
```
┌─────────────────────────────────────────────────────────┐
│ Матрица компетенций команды                    [+ Пригласить] │
├──────────────┬─────────┬─────────┬─────────┬─────────┤
│ Навык        │ Иванов  │ Петров  │ Сидоров │ Козлов  │
├──────────────┼─────────┼─────────┼─────────┼─────────┤
│ ST язык      │   🟢    │   🟡    │   🔴    │   🟢    │
│ Modbus RTU   │   🟢    │   🟢    │   🟡    │   🔴    │
│ ПЧ Siemens   │   🟡    │   🔴    │   🟢    │   🟡    │
│ Электробезоп.│   🟢    │   🟢    │   🟢    │   🟡    │
└──────────────┴─────────┴─────────┴─────────┴─────────┘

Легенда:
🔴 Не знает / Не подтверждено
🟡 В процессе изучения
🟢 Подтверждено
```

#### Tailwind классы:
```html
<!-- Таблица -->
<table class="min-w-full divide-y divide-gray-300 bg-white shadow-sm rounded-lg">
  <thead class="bg-gray-50">
    <tr>
      <th class="sticky left-0 z-10 bg-gray-50 px-6 py-3 text-left text-sm font-semibold text-gray-900">Навык</th>
      <th class="px-6 py-3 text-center text-sm font-semibold text-gray-900">Иванов И.И.</th>
      <!-- ... -->
    </tr>
  </thead>
  <tbody class="divide-y divide-gray-200">
    <tr>
      <td class="sticky left-0 z-10 bg-white px-6 py-4 text-sm font-medium text-gray-900">ST язык</td>
      <td class="px-6 py-4 text-center">
        <!-- Tooltip wrapper -->
        <div class="group relative inline-block">
          <!-- Статус кружок -->
          <span class="inline-flex h-8 w-8 items-center justify-center rounded-full bg-green-500 cursor-pointer">
            <svg class="h-4 w-4 text-white" fill="currentColor" viewBox="0 0 20 20">
              <path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" />
            </svg>
          </span>
          
          <!-- Tooltip -->
          <div class="invisible group-hover:visible absolute z-10 w-48 p-2 mt-1 text-xs text-white bg-gray-900 rounded-md shadow-lg -translate-x-1/2 left-1/2">
            Иванов И.И. сдал тест<br>
            <span class="text-gray-400">12.01.2026</span>
          </div>
        </div>
      </td>
    </tr>
  </tbody>
</table>
```

#### Функционал:

1. **Кнопка "Пригласить сотрудника"**
   - Открывает modal с формой
   - Email + роль (admin/member)
   - Отправка через ActionMailer
   - Turbo Frame для обновления без перезагрузки

2. **Tooltip при наведении на кружок**
   - Имя сотрудника
   - Дата подтверждения
   - Кто подтвердил (если не самоподтверждение)

3. **Клик на кружок**
   - Открывает Slide-over с деталями:
     - История прогресса
     - Кнопки "Подтвердить" / "Отклонить"
     - Комментарии

4. **Фильтры**
   - По статусу (все / требуют подтверждения)
   - По сотруднику
   - По навыку

---

### 1.2. Редактор карт компании

#### URL: `/organization/:id/roadmaps`

#### Внешний вид:
```
┌─────────────────┬──────────────────────────────────────┐
│ Карты компании  │ Редактирование: PLC Roadmap          │
│                 │                                      │
│ [+] Новая карта │ ┌────────────────────────────────┐  │
│                 │ │  SVG Roadmap                   │  │
│ 📊 PLC Roadmap  │ │  [Кликабельные узлы]           │  │
│ 📊 SCADA Road   │ │                                │  │
│ 📊 Безопасность │ └────────────────────────────────┘  │
│                 │                                      │
│                 │ При клике на узел:                   │
│                 │ ┌────────────────────────────────┐  │
│                 │ │ Настройки узла "Modbus RTU"    │  │
│                 │ │                                │  │
│                 │ │ [📎] Наши проекты:             │  │
│                 │ │ • setup.pdf                    │  │
│                 │ │ • modbus_config.xlsx           │  │
│                 │ │                                │  │
│                 │ │ [+] Добавить файл/ссылку       │  │
│                 │ └────────────────────────────────┘  │
└─────────────────┴──────────────────────────────────────┘
```

#### Функционал:
1. Sidebar со списком карт
2. Клик на узел → Turbo Frame с формой
3. Добавление внутренних материалов:
   - Ссылки на Google Drive
   - Прикрепление PDF
   - Видео-инструкции

---

### 1.3. Уведомления для подтверждения

#### Расположение: Notification bell в header

```html
<!-- Header notification -->
<button class="relative p-2 text-gray-400 hover:text-gray-500">
  <svg class="h-6 w-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
    <path d="M15 17h5l-1.405-1.405A2.032 2.032 0 0118 14.158V11a6.002 6.002 0 00-4-5.659V5a2 2 0 10-4 0v.341C7.67 6.165 6 8.388 6 11v3.159c0 .538-.214 1.055-.595 1.436L4 17h5m6 0v1a3 3 0 11-6 0v-1m6 0H9" />
  </svg>
  <!-- Badge -->
  <span class="absolute top-0 right-0 block h-5 w-5 rounded-full bg-red-500 text-xs text-white flex items-center justify-center">3</span>
</button>

<!-- Dropdown -->
<div class="absolute right-0 mt-2 w-80 bg-white rounded-lg shadow-xl ring-1 ring-black ring-opacity-5">
  <div class="p-4">
    <h3 class="text-sm font-semibold text-gray-900">Ожидают подтверждения</h3>
  </div>
  <ul class="divide-y divide-gray-100">
    <li class="p-4 hover:bg-gray-50">
      <div class="flex gap-3">
        <span class="inline-flex h-10 w-10 items-center justify-center rounded-full bg-blue-100 text-blue-600">ИИ</span>
        <div class="flex-1">
          <p class="text-sm font-medium text-gray-900">Иванов И.И. отметил "Modbus RTU"</p>
          <p class="text-xs text-gray-500">2 часа назад</p>
          <div class="mt-2 flex gap-2">
            <button class="text-xs px-3 py-1 bg-green-600 text-white rounded-md hover:bg-green-700">Подтвердить</button>
            <button class="text-xs px-3 py-1 bg-gray-200 text-gray-700 rounded-md hover:bg-gray-300">Отклонить</button>
          </div>
        </div>
      </div>
    </li>
  </ul>
</div>
```

---

## 👨‍💻 2. РОЛЬ: Инженер (Member)

**Персона:** Сотрудник компании, инженер АСУТП  
**URL:** `/dashboard` или `/my-learning`

### 2.1. Главный дашборд

#### Внешний вид:
```
┌──────────────────────────────────────────────────────────┐
│ Мое обучение                                      40%    │
│ [████████░░░░░░░░] 12 из 30 навыков                      │
├──────────────────────────────────────────────────────────┤
│                                                          │
│  [Roadmap SVG - как roadmap.sh]                          │
│                                                          │
│  Зеленые узлы = изучено                                  │
│  Желтые = в процессе                                     │
│  Серые = не начато                                       │
│                                                          │
└──────────────────────────────────────────────────────────┘

┌───────── Sidebar ─────────┐
│ 📋 Мои задачи             │
│                           │
│ 🔴 Срочно:                │
│ • Изучить ПИД             │
│   (от Иванова)            │
│                           │
│ 🟡 На этой неделе:        │
│ • Modbus TCP              │
│ • Настройка ПЧ            │
│                           │
│ ✅ Завершено:             │
│ • ST язык (12.01)         │
└───────────────────────────┘
```

#### Tailwind классы:
```html
<!-- Progress bar -->
<div class="mb-8">
  <div class="flex justify-between mb-2">
    <span class="text-sm font-medium text-gray-700">Прогресс обучения</span>
    <span class="text-sm font-medium text-indigo-600">40%</span>
  </div>
  <div class="w-full bg-gray-200 rounded-full h-3">
    <div class="bg-indigo-600 h-3 rounded-full transition-all duration-300" style="width: 40%"></div>
  </div>
  <p class="mt-1 text-xs text-gray-500">12 из 30 навыков освоено</p>
</div>

<!-- Sidebar задач -->
<aside class="w-80 bg-white border-l border-gray-200 p-6">
  <h3 class="text-lg font-semibold text-gray-900 mb-4">📋 Мои задачи</h3>
  
  <!-- Срочные -->
  <div class="mb-6">
    <h4 class="text-sm font-semibold text-red-600 mb-2">🔴 Срочно</h4>
    <ul class="space-y-2">
      <li class="p-3 bg-red-50 border-l-4 border-red-500 rounded-r">
        <p class="text-sm font-medium text-gray-900">Изучить ПИД-регулирование</p>
        <p class="text-xs text-gray-500">Поставил: Иванов С.С.</p>
        <p class="text-xs text-red-600 mt-1">До: 15.01.2026</p>
      </li>
    </ul>
  </div>
  
  <!-- На этой неделе -->
  <div class="mb-6">
    <h4 class="text-sm font-semibold text-yellow-600 mb-2">🟡 На этой неделе</h4>
    <ul class="space-y-2">
      <li class="p-3 bg-yellow-50 border-l-4 border-yellow-500 rounded-r">
        <p class="text-sm font-medium text-gray-900">Modbus TCP</p>
      </li>
    </ul>
  </div>
</aside>
```

---

### 2.2. Интерактивность при клике на навык

#### Slide-over панель (Hotwire Turbo Frame):
```html
<!-- Backdrop -->
<div class="fixed inset-0 bg-gray-500 bg-opacity-75 transition-opacity" data-action="click->slide#close"></div>

<!-- Slide-over -->
<div class="fixed inset-y-0 right-0 max-w-2xl w-full bg-white shadow-xl transform transition-transform" data-slide-target="panel">
  
  <!-- Header -->
  <div class="flex items-center justify-between border-b border-gray-200 p-6">
    <h2 class="text-xl font-semibold text-gray-900">Modbus RTU / TCP</h2>
    <button data-action="click->slide#close" class="text-gray-400 hover:text-gray-500">
      <svg class="h-6 w-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
      </svg>
    </button>
  </div>
  
  <!-- Content -->
  <div class="overflow-y-auto p-6 space-y-6">
    
    <!-- Общая теория (из базы) -->
    <div class="prose max-w-none">
      <h3>Теория</h3>
      <p>Modbus — это открытый протокол связи...</p>
    </div>
    
    <!-- ⚠️ Блок компании (ВАЖНО) -->
    <div class="rounded-lg bg-blue-50 p-6 border-l-4 border-blue-500">
      <div class="flex gap-3">
        <svg class="h-6 w-6 text-blue-600 flex-shrink-0" fill="currentColor" viewBox="0 0 20 20">
          <path fill-rule="evenodd" d="M18 10a8 8 0 11-16 0 8 8 0 0116 0zm-7-4a1 1 0 11-2 0 1 1 0 012 0zM9 9a1 1 0 000 2v3a1 1 0 001 1h1a1 1 0 100-2v-3a1 1 0 00-1-1H9z" />
        </svg>
        <div>
          <h4 class="text-sm font-semibold text-blue-900 mb-2">Важно для нашего завода!</h4>
          <p class="text-sm text-blue-800 mb-3">На нашем заводе мы используем настройки <code class="bg-white px-1 py-0.5 rounded">9600 8N1</code></p>
          <a href="#" class="inline-flex items-center gap-2 text-sm font-medium text-blue-600 hover:text-blue-700">
            <svg class="h-4 w-4" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 10v6m0 0l-3-3m3 3l3-3m2 8H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
            </svg>
            Скачать setup.pdf
          </a>
        </div>
      </div>
    </div>
    
  </div>
  
  <!-- Footer с кнопками -->
  <div class="border-t border-gray-200 p-6 flex gap-3">
    <button class="flex-1 px-4 py-3 bg-indigo-600 text-white rounded-lg font-semibold hover:bg-indigo-700">
      ✓ Отметить изученным
    </button>
    <button class="px-4 py-3 bg-white border border-gray-300 rounded-lg font-semibold text-gray-700 hover:bg-gray-50">
      Позже
    </button>
  </div>
  
</div>
```

---

## 🎓 3. РОЛЬ: Студент (Free Agent / B2C)

**Персона:** Студент, самоучка, безработный  
**URL:** `/roadmap/plc-developer` (публичный доступ)

### 3.1. Ограничения для студентов

| Функция | Free Agent | Paid Student | Member (B2B) |
|---------|-----------|--------------|--------------|
| Просмотр roadmap | ✅ | ✅ | ✅ |
| Отметка прогресса | ❌ Paywall | ✅ | ✅ |
| Статистика | ❌ Paywall | ✅ | ✅ |
| Вопросы для самопроверки | ❌ Paywall | ✅ | ✅ |
| Корпоративные материалы | ❌ | ❌ | ✅ |
| Матрица команды | ❌ | ❌ | ✅ (Admin) |

### 3.2. Paywall экран

```html
<!-- Когда Free Agent пытается отметить навык -->
<div class="fixed inset-0 bg-gray-900 bg-opacity-90 flex items-center justify-center z-50">
  <div class="bg-white rounded-2xl max-w-2xl w-full p-8 relative">
    
    <!-- Close button -->
    <button class="absolute top-4 right-4 text-gray-400 hover:text-gray-500">
      <svg class="h-6 w-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
      </svg>
    </button>
    
    <!-- Content -->
    <div class="text-center">
      <div class="mx-auto h-16 w-16 bg-gradient-to-br from-indigo-500 to-purple-600 rounded-full flex items-center justify-center mb-6">
        <svg class="h-8 w-8 text-white" fill="none" viewBox="0 0 24 24" stroke="currentColor">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z" />
        </svg>
      </div>
      
      <h2 class="text-3xl font-bold text-gray-900 mb-4">Отслеживайте свой прогресс!</h2>
      <p class="text-lg text-gray-600 mb-8">Получите полный доступ к платформе и ускорьте свое обучение</p>
      
      <!-- УТП (Уникальные торговые предложения) -->
      <div class="grid grid-cols-1 md:grid-cols-3 gap-6 mb-8 text-left">
        <div class="flex gap-3">
          <svg class="h-6 w-6 text-green-500 flex-shrink-0" fill="currentColor" viewBox="0 0 20 20">
            <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm3.707-9.293a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" />
          </svg>
          <div>
            <h3 class="font-semibold text-gray-900">Отслеживание прогресса</h3>
            <p class="text-sm text-gray-600">Видьте, сколько навыков изучено</p>
          </div>
        </div>
        
        <div class="flex gap-3">
          <svg class="h-6 w-6 text-green-500 flex-shrink-0" fill="currentColor" viewBox="0 0 20 20">
            <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm3.707-9.293a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" />
          </svg>
          <div>
            <h3 class="font-semibold text-gray-900">Тесты для самопроверки</h3>
            <p class="text-sm text-gray-600">50+ вопросов по каждому навыку</p>
          </div>
        </div>
        
        <div class="flex gap-3">
          <svg class="h-6 w-6 text-green-500 flex-shrink-0" fill="currentColor" viewBox="0 0 20 20">
            <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm3.707-9.293a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" />
          </svg>
          <div>
            <h3 class="font-semibold text-gray-900">Статистика обучения</h3>
            <p class="text-sm text-gray-600">Графики, дэшборды, аналитика</p>
          </div>
        </div>
      </div>
      
      <!-- Pricing -->
      <div class="bg-gradient-to-br from-indigo-50 to-purple-50 rounded-xl p-6 mb-6">
        <div class="flex items-baseline justify-center gap-2 mb-2">
          <span class="text-4xl font-bold text-gray-900">490₽</span>
          <span class="text-gray-600">/месяц</span>
        </div>
        <p class="text-sm text-gray-600">или 4900₽/год (экономия 17%)</p>
      </div>
      
      <!-- CTA -->
      <button class="w-full py-4 px-6 bg-gradient-to-r from-indigo-600 to-purple-600 text-white rounded-lg font-bold text-lg hover:from-indigo-700 hover:to-purple-700 transition-all transform hover:scale-105 shadow-lg">
        Начать обучение →
      </button>
      
      <p class="mt-4 text-sm text-gray-500">
        Или <a href="#" class="font-semibold text-indigo-600 hover:text-indigo-700">посмотрите корпоративные тарифы</a>
      </p>
    </div>
    
  </div>
</div>
```

### 3.3. УТП для B2C клиентов (студентов)

#### 🎯 Ключевые преимущества:

1. **Структурированное обучение**
   - Четкий пошаговый путь от новичка до эксперта
   - Без хаоса онлайн-курсов и YouTube

2. **Самопроверка**
   - Тесты после каждого навыка
   - Понятно, готов ли ты к собеседованию

3. **Отслеживание прогресса**
   - Мотивация через визуализацию
   - Чувство достижения

4. **Готовое портфолио**
   - Экспорт резюме навыков в PDF
   - "Я знаю Modbus, ПЧ, SCADA" — подтверждено платформой

5. **Сообщество** (будущее)
   - Форум с вопросами
   - Менторство от опытных инженеров

---

## 🏗️ Архитектура данных

### Модели:

```ruby
# app/models/skill.rb
class Skill < ApplicationRecord
  has_many :user_skills
  has_many :users, through: :user_skills
  has_many :organization_skill_materials # корпоративные материалы
end

# app/models/user_skill.rb
class UserSkill < ApplicationRecord
  belongs_to :user
  belongs_to :skill
  
  enum :status, { not_started: 0, in_progress: 1, completed: 2, verified: 3 }
  # verified = подтверждено админом
end

# app/models/organization_skill_material.rb
class OrganizationSkillMaterial < ApplicationRecord
  belongs_to :organization
  belongs_to :skill
  
  # Поля:
  # - title: "Наши настройки Modbus"
  # - content: "На заводе используем 9600 8N1"
  # - attachment: (ActiveStorage)
  # - url: "https://drive.google.com/..."
end

# app/models/task.rb
class Task < ApplicationRecord
  belongs_to :user # кому поставлено
  belongs_to :assigned_by, class_name: 'User' # кто поставил
  belongs_to :skill
  
  enum :priority, { low: 0, medium: 1, high: 2, urgent: 3 }
  # deadline: datetime
end
```

---

## 🚀 План реализации (Priority Order)

### Phase 1: Базовый функционал (MVP)
1. ✅ User, Organization, Membership (готово)
2. ⬜ Skill модель
3. ⬜ UserSkill (связь многие-ко-многим с статусом)
4. ⬜ Базовый roadmap для инженера (с прогресс-баром)
5. ⬜ Отметка "Изучено"

### Phase 2: Для менеджеров
6. ⬜ Матрица компетенций (таблица)
7. ⬜ Инвайты сотрудников (ActionMailer)
8. ⬜ Уведомления для подтверждения

### Phase 3: Корпоративные материалы
9. ⬜ OrganizationSkillMaterial модель
10. ⬜ Редактор карт (добавление файлов/ссылок)
11. ⬜ Slide-over с корпоративным блоком

### Phase 4: Задачи и управление
12. ⬜ Task модель
13. ⬜ Sidebar "Мои задачи"
14. ⬜ Назначение задач инженерам

### Phase 5: B2C и монетизация
15. ⬜ Paywall для Free Agents
16. ⬜ Stripe интеграция
17. ⬜ Тесты для самопроверки
18. ⬜ Статистика обучения

---

## 📐 Wireframes (ASCII)

### Админ — Матрица компетенций:
```
+--------------------------------------------------+
| industrialPROFI          [🔔3] [👤 Иванов]      |
+--------------------------------------------------+
| Матрица компетенций            [+ Пригласить]   |
+--------+-------+-------+-------+-------+--------+
| Навык  | User1 | User2 | User3 | User4 | User5  |
+--------+-------+-------+-------+-------+--------+
| ST     |  🟢  |  🟡  |  🔴  |  🟢  |  🟡   |
| Modbus |  🟢  |  🟢  |  🟡  |  🔴  |  🟢   |
| ПЧ     |  🟡  |  🔴  |  🟢  |  🟡  |  🟢   |
+--------+-------+-------+-------+-------+--------+
```

### Инженер — Дашборд:
```
+--------------------------------------------------+
| Прогресс: [████████░░░░] 40% (12/30)            |
+--------------------------------------------------+
|                          | 📋 Мои задачи        |
|  [SVG Roadmap]           |                      |
|                          | 🔴 Срочно:           |
|  [Клик] → Slide-over     | • ПИД (от админа)    |
|                          |                      |
|                          | 🟡 На неделе:        |
|                          | • Modbus             |
+--------------------------------------------------+
```

---

**Дата создания:** 2026-01-08  
**Версия:** 1.0  
**Статус:** Спецификация готова к реализации
