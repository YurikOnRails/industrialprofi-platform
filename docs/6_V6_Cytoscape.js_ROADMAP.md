Это отличный скриншот! Текущая схема выглядит понятно, но она **статична**. Если ты захочешь добавить новый блок "Кибербезопасность" между уровнями, тебе придется перерисовывать картинку.

Переход на **Cytoscape.js** решит эту проблему: схема будет строиться сама на лету из базы данных.

Вот пошаговый план внедрения **Cytoscape.js + Dagre** (алгоритм для иерархических схем) в Rails 8 с Importmaps, чтобы получить стиль `roadmap.sh`.

---

### Шаг 1: Подключение библиотек (Rails 8 Importmaps)

Нам нужны три вещи: само ядро Cytoscape, расширение для раскладки `dagre` (чтобы строить дерево сверху-вниз) и зависимость `dagre`.

Выполни в терминале:

```bash
bin/importmap pin cytoscape
bin/importmap pin dagre
bin/importmap pin cytoscape-dagre

```

Проверь `config/importmap.rb`. Там должны появиться эти записи.

---

### Шаг 2: Подготовка данных (Ruby)

Cytoscape ждет JSON в формате `{ nodes: [], edges: [] }`. Не отправляй "сырые" данные из контроллера. Сделай для этого отдельный класс-презентер или сервис.

Создай файл `app/services/roadmap_graph_builder.rb`:

```ruby
class RoadmapGraphBuilder
  def initialize(user, roadmap)
    @user = user
    @roadmap = roadmap
  end

  def build
    {
      nodes: nodes,
      edges: edges
    }
  end

  private

  def nodes
    # Берем все навыки этого роадмапа
    @roadmap.skills.includes(:skill_category).map do |skill|
      progress = @user.user_progresses.find_by(skill: skill)
      status = progress&.status || 'locked' # pending, verified, rejected
      
      {
        data: {
          id: skill.id.to_s,
          label: skill.title,
          category: skill.skill_category&.name, # Группировка (желтые блоки на скрине)
          status: status, # Для раскраски
          shape: 'round-rectangle' 
        }
      }
    end
  end

  def edges
    # Строим связи на основе SkillDependency
    # Предполагаем, что у тебя есть SkillDependency(skill_id, next_skill_id)
    dependencies = SkillDependency.where(skill_id: @roadmap.skill_ids)
    
    dependencies.map do |dep|
      {
        data: {
          id: "edge_#{dep.skill_id}_#{dep.next_skill_id}",
          source: dep.skill_id.to_s,
          target: dep.next_skill_id.to_s
        }
      }
    end
  end
end

```

**В контроллере (`RoadmapsController`):**

```ruby
def show
  @roadmap = Roadmap.find(params[:id])
  @graph_data = RoadmapGraphBuilder.new(current_user, @roadmap).build
end

```

---

### Шаг 3: Stimulus Controller (JS магия)

Создай `app/javascript/controllers/roadmap_controller.js`.
Этот код сделает твою карту интерактивной и стильной.

```javascript
import { Controller } from "@hotwired/stimulus"
import cytoscape from "cytoscape"
import dagre from "cytoscape-dagre"

// Регистрируем расширение dagre
cytoscape.use(dagre)

export default class extends Controller {
  static values = { elements: Object }
  static targets = ["container"]

  connect() {
    this.initCy()
  }

  initCy() {
    const elements = this.elementsValue

    this.cy = cytoscape({
      container: this.containerTarget,
      elements: elements,

      // --- 1. ЛЕЙАУТ (Структура как на скрине) ---
      layout: {
        name: 'dagre',
        rankDir: 'TB', // Top to Bottom (Сверху вниз)
        nodeSep: 50,   // Отступ между узлами
        rankSep: 80,   // Отступ между уровнями
        padding: 20
      },

      // --- 2. СТИЛИ (Tailwind Style) ---
      style: [
        {
          selector: 'node',
          style: {
            'label': 'data(label)',
            'width': 'label', // Ширина по тексту
            'height': 40,
            'padding': '12px',
            'shape': 'round-rectangle',
            'text-valign': 'center',
            'text-halign': 'center',
            'font-family': 'Inter, sans-serif',
            'font-size': '12px',
            'font-weight': '600',
            'color': '#1e293b', // slate-800
            'background-color': '#ffffff',
            'border-width': 1,
            'border-color': '#cbd5e1', // slate-300
            'shadow-blur': 4,
            'shadow-color': '#000000',
            'shadow-opacity': 0.1,
            'text-wrap': 'wrap',
            'text-max-width': 120
          }
        },
        // Стили статусов (раскраска)
        {
          selector: 'node[status = "verified"]',
          style: {
            'background-color': '#ecfdf5', // green-50
            'border-color': '#10b981',     // green-500
            'color': '#065f46'             // green-800
          }
        },
        {
          selector: 'node[status = "pending"]',
          style: {
            'background-color': '#fefce8', // yellow-50
            'border-color': '#eab308',     // yellow-500
            'color': '#854d0e'             // yellow-800
          }
        },
        // Линии (связи)
        {
          selector: 'edge',
          style: {
            'width': 2,
            'line-color': '#94a3b8', // slate-400
            'target-arrow-color': '#94a3b8',
            'target-arrow-shape': 'triangle',
            'curve-style': 'bezier' // Плавные линии как на roadmap.sh
          }
        },
        // Ховер эффект
        {
          selector: 'node:active',
          style: {
            'overlay-opacity': 0
          }
        }
      ],

      // Отключаем зум колесиком, если это мешает (опционально)
      zoomingEnabled: true, 
      userZoomingEnabled: false, 
      panningEnabled: true,
      boxSelectionEnabled: false
    })

    // --- 3. СОБЫТИЯ (Клик -> Сайдбар) ---
    this.cy.on('tap', 'node', (evt) => {
      const skillId = evt.target.id()
      this.openSidebar(skillId)
    })
  }

  openSidebar(skillId) {
    // Используем Turbo для загрузки содержимого в сайдбар
    const frame = document.getElementById("sidebar")
    if (frame) {
        frame.src = `/skills/${skillId}/preview`
    }
  }
}

```

---

### Шаг 4: View (HTML)

Вставь это в `app/views/roadmaps/show.html.erb`:

```erb
<div class="relative w-full h-screen flex bg-slate-50">
  
  <div 
    class="flex-1 h-full"
    data-controller="roadmap"
    data-roadmap-elements-value="<%= @graph_data.to_json %>"
  >
    <div data-roadmap-target="container" class="w-full h-full"></div>
  </div>

  <div class="w-96 bg-white border-l border-gray-200 h-full shadow-xl z-10 overflow-y-auto">
    <turbo-frame id="sidebar">
       <div class="p-10 text-center text-gray-500">
         <p>Кликните на навык,<br>чтобы увидеть детали.</p>
       </div>
    </turbo-frame>
  </div>
</div>

```

---

### Почему это решение лучше SVG?

1. **Масштабируемость:** Твой график теперь "живой". Если ты добавишь в админке новую связь "ПЛК -> SCADA", карта перерисуется сама.
2. **Стиль:** Мы использовали цвета Tailwind (slate, green-50 и т.д.) прямо внутри JS-конфига. Это выглядит чисто и профессионально.
3. **Dagre Layout:** Этот алгоритм автоматически выравнивает блоки в иерархию (как на твоем скриншоте, только ровнее).
4. **Сайдбар:** Логика клика интегрирована через Turbo Frames. Никаких перезагрузок страниц.

Попробуй реализовать этот код. Если `dagre` не будет подгружаться (иногда бывают нюансы с импортами), я дам альтернативный способ подключения через CDN, но этот вариант самый "Rails Way".








ПРОМПТ ДЛЯ ИНТЕГРАЦИИ ЭТОГО ФУНКЦИОНАЛА:

Ты — Senior Fullstack Ruby on Rails Engineer с фокусом на создание качественного UI/UX.
Наша цель: Заменить статические SVG-схемы на динамические интерактивные графы с использованием **Cytoscape.js**.
Стек: Rails 8, Importmaps, Stimulus, Turbo, Tailwind CSS.

Твоя задача — реализовать функционал пошагово, интегрируя профессиональный дизайн (Tailwind UI style) в техническую реализацию.

### ШАГ 1: Настройка окружения (Importmaps)
Напиши команды терминала и изменения в `config/importmap.rb` для подключения:
1. `cytoscape`
2. `dagre` (алгоритм лейаута)
3. `cytoscape-dagre` (адаптер)
*Важно:* Учти нюансы Rails 8 Importmaps, чтобы расширение dagre корректно регистрировалось.

### ШАГ 2: Бэкенд (Подготовка данных)
Создай сервис `app/services/roadmaps/graph_builder.rb`.
Он должен принимать `user` и `roadmap` и возвращать Hash `{ nodes: [], edges: [] }`.

**Требования к данным:**
1. Оптимизация: Используй `.includes`, чтобы избежать N+1 запросов.
2. Структура узлов:
   - **Категории (Parents):** `id`, `label`.
   - **Навыки (Children):** `id`, `label`, `parent` (id категории), `status`.
   - **Статусы:** 'verified', 'pending', 'locked' (если родитель не сдан), 'default'.
3. Структура связей (Edges): `source`, `target` на основе модели `SkillDependency`.

### ШАГ 3: Фронтенд (Stimulus Controller & UI)
Создай контроллер `app/javascript/controllers/roadmap_controller.js`.

**А. Логика инициализации:**
- Подключи Cytoscape и Dagre.
- Layout конфиг: `{ name: 'dagre', rankDir: 'TB', nodeSep: 60, rankSep: 100, padding: 40 }`.
- Обработка клика (`tap`): Получить ID узла -> найти `<turbo-frame id="sidebar">` -> изменить его `src` на `/skills/:id/preview`.

**Б. Дизайн фона (Background Pattern):**
Примени CSS прямо к DOM-элементу контейнера графа (до инициализации Cytoscape), чтобы создать эффект профессиональной "миллиметровки" (как в Linear/Miro):
- `background-color`: `#f8fafc` (Slate-50).
- `background-image`: `radial-gradient(#cbd5e1 1px, transparent 1px)`.
- `background-size`: `24px 24px`.

**В. Стилизация узлов (Tailwind UI emulation inside Canvas):**
Переведи эти визуальные требования в объект `style` для Cytoscape.

1. **Карточки навыков (Nodes):**
   - Форма: `round-rectangle` (border-radius ~8px).
   - Тень: Эмулируй `shadow-sm` (`shadow-blur: 12`, `shadow-color: #000`, `shadow-opacity: 0.08`, `shadow-offset-y: 4`).
   - Фон: `#ffffff` (White).
   - Текст: Шрифт `Inter`, вес 600, цвет `#1e293b` (Slate-800).
   - Padding: `16px` (много воздуха).
   - Text Wrap: `wrap`, max-width `140px`.

2. **Статусы (Цвета границ и фонов):**
   - **Verified:** Border `#10b981` (Emerald-500), BG `#ecfdf5` (Emerald-50).
   - **Pending:** Border `#fbbf24` (Amber-400), BG `#fffbeb` (Amber-50).
   - **Default:** Border `#e2e8f0` (Slate-200), BG `#ffffff`. Hover эффект: Border `#6366f1` (Indigo-500).

3. **Категории (Группы):**
   - Фон `#f8fafc` (Slate-50), Граница dashed `#cbd5e1` (Slate-300).
   - Лейбл: Uppercase, маленький шрифт, цвет `#64748b` (Slate-500).

4. **Связи (Edges):**
   - Плавные линии (`bezier`), цвет `#cbd5e1`, стрелки треугольные.

### ШАГ 4: View
Напиши код для `app/views/roadmaps/show.html.erb`.
- Контейнер для графа (во весь экран).
- Сайдбар справа (фиксированный, с `turbo-frame id="sidebar"`).
- Подключение Stimulus контроллера.

**Результат:** Выдай мне готовый код для всех 4 шагов, готовый к копированию.