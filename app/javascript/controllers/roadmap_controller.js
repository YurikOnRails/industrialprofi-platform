import { Controller } from "@hotwired/stimulus"

// Stimulus контроллер для управления интерактивной дорожной картой
// Обрабатывает клики на элементы SVG и управляет боковой панелью (Sidebar)
export default class extends Controller {
    // Targets - элементы DOM, с которыми мы работаем
    static targets = ["drawer", "markBtn"]

    // Values - данные, которые хранятся в контроллере
    static values = {
        activeKey: String  // Текущий активный ключ навыка (например "modbus")
    }

    // Вызывается при инициализации контроллера
    connect() {
        console.log("🚀 Roadmap controller подключен!")
        // Загружаем прогресс пользователя из localStorage при старте
        this.loadProgress()
    }

    // === ACTION: Открыть боковую панель с деталями навыка ===
    // Вызывается при клике на элемент SVG
    // event.currentTarget - это элемент <g> с атрибутом data-roadmap-key-param
    open(event) {
        // Получаем ключ навыка из data-атрибута (например "modbus", "basics", "hardware")
        const key = event.currentTarget.dataset.roadmapKeyParam
        console.log(`📍 Открываем навык: ${key}`)

        // Сохраняем ключ и ID текущего элемента
        this.activeKeyValue = key
        this.currentElementId = event.currentTarget.id  // например "node-modbus"

        // Обновляем src у Turbo Frame, чтобы загрузить контент с сервера
        const turboFrame = document.getElementById('skill_details')
        if (turboFrame) {
            // Формируем URL: /plc-developer/skills/modbus
            turboFrame.src = `/plc-developer/skills/${key}`

            // Показываем боковую панель и backdrop
            this.showDrawer()
        }
    }

    // === ACTION: Закрыть боковую панель ===
    close() {
        console.log("❌ Закрываем sidebar")
        this.hideDrawer()
    }

    // === ACTION: Пометить/снять отметку "Изучено" ===
    // Вызывается при клике на кнопку "Пометить как изученное"
    toggleDone(event) {
        const nodeId = this.currentElementId
        if (!nodeId) {
            console.warn("⚠️ Нет активного элемента для отметки")
            return
        }

        // Получаем список изученных навыков из localStorage
        const completed = this.getCompletedList()
        const index = completed.indexOf(nodeId)

        if (index > -1) {
            // Навык уже изучен - снимаем отметку
            completed.splice(index, 1)
            console.log(`⬜ Снята отметка с ${nodeId}`)
        } else {
            // Навык не изучен - добавляем отметку
            completed.push(nodeId)
            console.log(`✅ Отмечен как изученный: ${nodeId}`)
        }

        // Сохраняем обновленный список в localStorage
        localStorage.setItem("plc_roadmap_progress", JSON.stringify(completed))

        // Применяем визуальные изменения к SVG элементу
        this.applyStyle(nodeId, index === -1)  // index === -1 значит мы только что добавили

        // Обновляем текст и стиль кнопки
        this.updateButtonState()
    }

    // === ВСПОМОГАТЕЛЬНЫЕ МЕТОДЫ ===

    // Показать боковую панель и backdrop
    showDrawer() {
        if (this.hasDrawerTarget) {
            // Убираем класс translate-x-full, чтобы панель выехала справа
            this.drawerTarget.classList.remove("translate-x-full")
        }

        const backdrop = document.getElementById('backdrop')
        if (backdrop) {
            backdrop.classList.remove("hidden")
        }
    }

    // Скрыть боковую панель и backdrop
    hideDrawer() {
        if (this.hasDrawerTarget) {
            // Добавляем класс translate-x-full, чтобы панель уехала вправо
            this.drawerTarget.classList.add("translate-x-full")
        }

        const backdrop = document.getElementById('backdrop')
        if (backdrop) {
            backdrop.classList.add("hidden")
        }
    }

    // Получить список изученных навыков из localStorage
    getCompletedList() {
        const data = localStorage.getItem("plc_roadmap_progress")
        return data ? JSON.parse(data) : []
    }

    // Загрузить прогресс при старте (применить стили к изученным навыкам)
    loadProgress() {
        const completed = this.getCompletedList()
        console.log(`📊 Загружен прогресс: ${completed.length} навыков изучено`)

        completed.forEach(nodeId => {
            this.applyStyle(nodeId, true)
        })
    }

    // Применить визуальный стиль к SVG элементу (зеленый = изучено)
    applyStyle(elementId, isDone) {
        const element = document.getElementById(elementId)
        if (!element) {
            console.warn(`⚠️ Элемент ${elementId} не найден в SVG`)
            return
        }

        // Находим прямоугольник внутри группы <g>
        const rect = element.querySelector('rect')
        if (rect) {
            if (isDone) {
                // Изучено: зеленый фон и обводка
                rect.style.fill = "#bbf7d0"      // Светло-зеленый (green-200)
                rect.style.stroke = "#16a34a"    // Темно-зеленый (green-600)
                rect.style.strokeWidth = "3px"
            } else {
                // Не изучено: сбрасываем inline стили (возвращаются CSS классы)
                rect.style.fill = ""
                rect.style.stroke = ""
                rect.style.strokeWidth = ""
            }
        }
    }

    // Обновить состояние кнопки "Пометить как изученное"
    updateButtonState() {
        if (!this.hasMarkBtnTarget) return

        const completed = this.getCompletedList()
        const isDone = completed.includes(this.currentElementId)

        const btn = this.markBtnTarget

        if (isDone) {
            // Навык изучен - показываем зеленую кнопку "Отменить"
            btn.classList.remove("bg-slate-900", "hover:bg-slate-800")
            btn.classList.add("bg-green-600", "hover:bg-green-700")
            btn.innerHTML = `
        <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
        </svg>
        <span>✅ Изучено (Отменить)</span>
      `
        } else {
            // Навык не изучен - показываем темную кнопку
            btn.classList.remove("bg-green-600", "hover:bg-green-700")
            btn.classList.add("bg-slate-900", "hover:bg-slate-800")
            btn.innerHTML = `
        <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"></path>
        </svg>
        <span>Пометить как изученное</span>
      `
        }
    }
}
