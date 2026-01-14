# Организация Views и Аудит Frontend-слоя (Rails 8 + Hotwire)

Этот документ описывает текущие проблемы в слое представлений (Views) и предлагает план рефакторинга для MVP. Наша цель — чистота кода, отсутствие дублирования и максимальное использование возможностей Turbo и Stimulus.

## 1. Результаты Аудита

### 🚩 Проблемы

1.  **Отсутствие единой системы Layouts**
    *   **Суть**: Файл `layouts/application.html.erb` является "пустой оболочкой". Хедеры и сайдбары подключаются вручную в каждом View (например, `render "dashboards/sidebar"` в `competency_matrices/show.html.erb`).
    *   **Риск**: При создании новой страницы легко забыть подключить навигацию. Изменение макета требует правки всех файлов.
    *   **Пример**: В `roadmaps/show_profession` вручную рендерится `shared/header` и `shared/footer`, а в `competency_matrices/show` — сайдбар.

2.  **God-Views (Божественные Представления)**
    *   **Суть**: Файл `app/views/roadmaps/show_profession.html.erb` содержит более 200 строк и огромный условный блок `if @use_cytoscape ... else ...`.
    *   **Риск**: Такой код сложно читать, тестировать и поддерживать. Это нарушает принцип единственной ответственности.

3.  **Дублирование кода (DRY violations)**
    *   **Breadcrumbs (Хлебные крошки)**: Реализованы хардкодом в каждом view (`competency_matrices/show` и `roadmaps/show`).
    *   **SVG Иконки**: Иконки вставлены инлайном (`<svg>...</svg>`) по всему коду. Это загрязняет HTML и усложняет смену дизайна.
    *   **Статусы и Бейджи**: Логика отображения цветов статусов (цвета Tailwind для "В процессе", "Завершено") размазана по views.

4.  **Смешанная логика UI**
    *   В `competency_matrices/show` блок статистики смешан с таблицей. Если мы захотим обновить только таблицу через Turbo, нам придется быть аккуратными, чтобы не задеть статистику, или обновлять всё вместе.

---

## 2. Стандарт организации Views для MVP

### 📂 Структура папок

```text
app/views/
├── layouts/
│   ├── application.html.erb      # Базовый (технический) лейаут (meta tags, assets)
│   ├── public.html.erb           # Для публичных страниц (Лендинг, Каталог): Header + Footer
│   └── dashboard.html.erb        # Для закрытой части (ЛК, Матрицы): Sidebar + Topbar
├── shared/
│   ├── components/               # Мелкие переиспользуемые элементы
│   │   ├── _breadcrumbs.html.erb
│   │   ├── _badge.html.erb
│   │   ├── _empty_state.html.erb
│   ├── icons/                    # Или использование хелпера
│   ├── _header.html.erb
│   └── _sidebar.html.erb
├── roadmaps/
│   ├── components/               # Специфичные для контроллера части
│   │   ├── _graph_view.html.erb
│   │   ├── _list_view.html.erb
│   │   └── _node_details.html.erb
│   └── show_profession.html.erb
└── competency_matrices/
    ├── components/
    │   ├── _stats_overview.html.erb
    │   └── _filter_bar.html.erb
    ├── _matrix_table.html.erb
    └── show.html.erb
```

### 🧩 Использование Partial'ов и Layouts

#### 1. Layouts (Макеты)
Вместо ручного вызова `render 'sidebar'`, контроллеры должны указывать layout.

**Пример `layouts/dashboard.html.erb`:**
```erb
<%# Наследуемся от application или используем его структуру %>
<% content_for :content do %>
  <div class="flex min-h-screen">
    <%= render "shared/sidebar" %>
    <div class="flex-1 lg:pl-72">
      <%= render "shared/topbar" %> <%# Если есть верхняя панель %>
      <main class="py-8 px-4">
        <%= yield %>
      </main>
    </div>
  </div>
<% end %>
<%= render template: "layouts/application" %>
```

**В контроллере:**
```ruby
class CompetencyMatricesController < ApplicationController
  layout "dashboard"
  # ...
end
```

#### 2. Компоненты (Strict Partials)
Все повторяющиеся UI-элементы выносим в `shared/components`. Передаем данные через `locals` (строгое требование, избегаем использования инстанс-переменных `@variable` внутри паршиалов, если это компонент).

**Пример `shared/components/_breadcrumbs.html.erb`:**
```erb
<nav aria-label="Breadcrumb">
  <ol class="flex items-center space-x-2">
    <% items.each do |item| %>
      <li><%# logic %></li>
    <% end %>
  </ol>
</nav>
```
Вызов: `<%= render "shared/components/breadcrumbs", items: [{ name: "Главная", url: root_path }, { name: "Матрица" }] %>`

---

## 3. План Рефакторинга

Мы будем действовать итеративно, чтобы не сломать приложение.

### Шаг 1: Унификация Layouts
1.  Создать `app/views/layouts/dashboard.html.erb`.
2.  Перенести туда логику сайдбара из `competency_matrices/show.html.erb`.
3.  Настроить контроллеры (`CompetencyMatricesController`, `DashboardsController`) на использование `layout "dashboard"`.
4.  Удалить ручной вызов `render "dashboards/sidebar"` из view файлов.

### Шаг 2: Очистка `show_profession.html.erb`
1.  Разделить огромный файл на два паршиала в папке `app/views/roadmaps/components/`:
    *   `_cytoscape_view.html.erb` (Вся логика с графом).
    *   `_timeline_view.html.erb` (Старая логика списка).
2.  В основном файле оставить только:
    ```erb
    <% if @use_cytoscape && @graph_data %>
      <%= render "roadmaps/components/cytoscape_view" %>
    <% else %>
      <%= render "roadmaps/components/timeline_view" %>
    <% end %>
    ```

### Шаг 3: Вынос SVG и Breadcrumbs
1.  Создать `ApplicationHelper#icon(name, classes: "")`. Можно использовать гем `heroicon` или просто читать SVG из папки `app/assets/icons`.
2.  Заменить инлайновые SVG на `<%= icon("check", classes: "w-5 h-5") %>`.
3.  Создать паршел для хлебных крошек.

## 4. Hotwire Best Practices (Чек-лист)

*   [ ] **Turbo Frames для изолированных частей**: Таблица матрицы, детали навыка в сайдбаре — это идеальные кандидаты для Frames.
*   [ ] **ID элементов**: Используйте хелпер `dom_id(record)` (например, `id="user_progress_15"`) вместо ручной склейки строк (`id="progress_<%= id %>"`). Это стандарт Rails.
*   [ ] **Turbo Streams для точечных обновлений**: При обновлении статуса навыка сервер должен возвращать `turbo_stream.replace` для конкретной ячейки, а не перерисовывать всю таблицу.

Этот план позволит навести порядок в коде за 2-3 часа работы и значительно упростит дальнейшую разработку.
