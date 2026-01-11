import { Controller } from "@hotwired/stimulus"
import cytoscape from "cytoscape"

/**
 * Универсальный Stimulus-контроллер для рендеринга интерактивных графов дорожных карт
 * с использованием библиотеки Cytoscape.js
 * 
 * Использование:
 *   <div data-controller="cytoscape-graph"
 *        data-cytoscape-graph-elements-value='{"nodes":[],"edges":[]}'
 *        data-cytoscape-graph-sidebar-frame-id-value="sidebar"
 *        data-cytoscape-graph-skill-path-template-value="/skills/:id/preview">
 *     <div data-cytoscape-graph-target="container" class="w-full h-full"></div>
 *   </div>
 */
export default class extends Controller {
    static targets = ["container"]

    static values = {
        elements: Object,           // JSON с nodes и edges из GraphBuilder
        sidebarFrameId: String,     // ID Turbo Frame для sidebar (default: "sidebar")
        skillPathTemplate: String   // Шаблон URL для preview навыка (default: "/skills/:id/preview")
    }

    // Цвета Tailwind UI для статусов узлов
    static nodeStyles = {
        verified: {
            borderColor: "#10b981",     // emerald-500
            backgroundColor: "#ecfdf5", // emerald-50
            borderWidth: 3
        },
        pending: {
            borderColor: "#f59e0b",     // amber-500
            backgroundColor: "#fffbeb", // amber-50
            borderWidth: 3
        },
        locked: {
            borderColor: "#94a3b8",     // slate-400
            backgroundColor: "#f1f5f9", // slate-100
            borderWidth: 2
        },
        default: {
            borderColor: "#cbd5e1",     // slate-300
            backgroundColor: "#ffffff", // white
            borderWidth: 2
        }
    }

    connect() {
        console.log("🚀 Cytoscape Graph controller подключен!")
        this.initializeCytoscape()
    }

    disconnect() {
        if (this.cy) {
            this.cy.destroy()
            console.log("🛑 Cytoscape Graph controller отключен")
        }
    }

    /**
     * Инициализация Cytoscape с данными и стилями
     */
    async initializeCytoscape() {
        const elements = this.elementsValue || { nodes: [], edges: [] }

        console.log("📦 Элементы:", elements.nodes.length, "узлов,", elements.edges.length, "связей")

        if (elements.nodes.length === 0) {
            console.warn("⚠️ Нет узлов для отображения")
            return
        }

        // Пробуем загрузить dagre для иерархической раскладки
        let layoutName = "breadthfirst" // fallback
        try {
            await this.loadDagreLayout()
            layoutName = "dagre"
            console.log("✅ Dagre layout загружен")
        } catch (error) {
            console.warn("⚠️ Dagre недоступен, используем breadthfirst layout:", error.message)
        }

        // Создаём экземпляр Cytoscape
        this.cy = cytoscape({
            container: this.containerTarget,
            elements: [...elements.nodes, ...elements.edges],
            style: this.buildStyles(),
            layout: this.buildLayout(layoutName),
            // Настройки взаимодействия
            minZoom: 0.3,
            maxZoom: 2,
            wheelSensitivity: 0.3,
            boxSelectionEnabled: false,
            autounselectify: true
        })

        // Сохраняем ссылку для доступа из консоли
        this.element.__cy = this.cy

        // Обработка кликов на узлы навыков
        this.cy.on("tap", "node[type = 'skill']", (event) => {
            this.handleSkillClick(event.target)
        })

        // Hover эффекты
        this.cy.on("mouseover", "node[type = 'skill']", (event) => {
            event.target.addClass("hover")
            this.containerTarget.style.cursor = "pointer"
        })

        this.cy.on("mouseout", "node[type = 'skill']", (event) => {
            event.target.removeClass("hover")
            this.containerTarget.style.cursor = "default"
        })

        console.log(`📊 Граф инициализирован: ${elements.nodes.length} узлов, ${elements.edges.length} связей (layout: ${layoutName})`)
    }

    /**
     * Загрузка dagre и регистрация плагина cytoscape-dagre
     */
    async loadDagreLayout() {
        // dagre и cytoscape-dagre — UMD модули, могут не работать с ESM
        // Загружаем через динамический импорт с обработкой ошибок
        try {
            const dagreModule = await import("dagre")
            window.dagre = dagreModule.default || dagreModule

            const cytoscapeDagre = await import("cytoscape-dagre")
            const registerDagre = cytoscapeDagre.default || cytoscapeDagre

            if (typeof registerDagre === "function") {
                registerDagre(cytoscape)
            }
        } catch (error) {
            // Если ESM импорт не работает, пробуем глобальный window.dagre
            if (window.dagre && window.cytoscapeDagre) {
                window.cytoscapeDagre(cytoscape)
            } else {
                throw new Error("Dagre не загружен")
            }
        }
    }

    /**
     * Конфигурация layout (dagre для иерархии или breadthfirst как fallback)
     */
    buildLayout(layoutName = "breadthfirst") {
        if (layoutName === "dagre") {
            return {
                name: "dagre",
                rankDir: "TB",           // Top to Bottom
                nodeSep: 60,             // Расстояние между узлами по горизонтали
                rankSep: 80,             // Расстояние между уровнями
                edgeSep: 30,             // Расстояние между рёбрами
                padding: 40,             // Отступы от краёв
                fit: true,               // Вписать в контейнер
                animate: true,           // Анимация при инициализации
                animationDuration: 500,
                spacingFactor: 1.2       // Множитель расстояний
            }
        }

        // Fallback: breadthfirst layout (встроенный в Cytoscape)
        return {
            name: "breadthfirst",
            directed: true,
            padding: 40,
            spacingFactor: 1.5,
            fit: true,
            animate: true,
            animationDuration: 500,
            avoidOverlap: true,
            nodeDimensionsIncludeLabels: true
        }
    }

    /**
     * Стили узлов и рёбер в формате Cytoscape
     */
    buildStyles() {
        const styles = this.constructor.nodeStyles

        return [
            // === Узлы категорий (Parent Nodes) ===
            {
                selector: "node[type = 'category']",
                style: {
                    "label": "data(label)",
                    "shape": "round-rectangle",
                    "background-color": "#f8fafc",
                    "border-width": 2,
                    "border-color": "#e2e8f0",
                    "border-style": "dashed",
                    "text-valign": "top",
                    "text-halign": "center",
                    "text-margin-y": -10,
                    "font-size": "16px",
                    "font-weight": "600",
                    "font-family": "Inter, system-ui, sans-serif",
                    "color": "#475569",
                    "padding": "20px",
                    "compound-sizing-wrt-labels": "include"
                }
            },

            // === Узлы навыков (Child Nodes) - базовый стиль ===
            {
                selector: "node[type = 'skill']",
                style: {
                    "label": "data(label)",
                    "shape": "round-rectangle",
                    "width": "180px",
                    "height": "50px",
                    "background-color": styles.default.backgroundColor,
                    "border-width": styles.default.borderWidth,
                    "border-color": styles.default.borderColor,
                    "text-valign": "center",
                    "text-halign": "center",
                    "font-size": "14px",
                    "font-weight": "500",
                    "font-family": "Inter, system-ui, sans-serif",
                    "color": "#1e293b",
                    "text-wrap": "wrap",
                    "text-max-width": "160px"
                }
            },

            // === Статус: Verified (Зелёный) ===
            {
                selector: "node[type = 'skill'][status = 'verified']",
                style: {
                    "background-color": styles.verified.backgroundColor,
                    "border-color": styles.verified.borderColor,
                    "border-width": styles.verified.borderWidth
                }
            },

            // === Статус: Pending (Жёлтый) ===
            {
                selector: "node[type = 'skill'][status = 'pending']",
                style: {
                    "background-color": styles.pending.backgroundColor,
                    "border-color": styles.pending.borderColor,
                    "border-width": styles.pending.borderWidth
                }
            },

            // === Статус: Locked (Серый) ===
            {
                selector: "node[type = 'skill'][status = 'locked']",
                style: {
                    "background-color": styles.locked.backgroundColor,
                    "border-color": styles.locked.borderColor,
                    "border-width": styles.locked.borderWidth,
                    "opacity": 0.7
                }
            },

            // === Hover эффект ===
            {
                selector: "node[type = 'skill'].hover",
                style: {
                    "border-color": "#6366f1", // indigo-500
                    "border-width": 3,
                    "z-index": 999
                }
            },

            // === Связи (Edges) ===
            {
                selector: "edge",
                style: {
                    "curve-style": "bezier",
                    "target-arrow-shape": "triangle",
                    "target-arrow-color": "#cbd5e1",
                    "line-color": "#cbd5e1",
                    "width": 2,
                    "arrow-scale": 1.2,
                    "opacity": 0.8
                }
            },

            // === Рекомендуемые связи (пунктирные) ===
            {
                selector: "edge[kind = 'recommended']",
                style: {
                    "line-style": "dashed",
                    "line-dash-pattern": [6, 3],
                    "opacity": 0.5
                }
            }
        ]
    }

    /**
     * Обработка клика на узел навыка
     * Обновляет src у Turbo Frame для загрузки деталей навыка
     */
    handleSkillClick(node) {
        const skillId = node.data("skillId")
        const skillKey = node.data("key")
        const label = node.data("label")

        if (!skillId) {
            console.warn("⚠️ Узел не содержит skillId")
            return
        }

        console.log(`📍 Клик на навык: ${label} (ID: ${skillId}, Key: ${skillKey})`)

        // Получаем Turbo Frame для sidebar
        const frameId = this.sidebarFrameIdValue || "sidebar"
        const turboFrame = document.getElementById(frameId)

        if (turboFrame) {
            // Формируем URL из шаблона, заменяя :id на реальный ID
            const pathTemplate = this.skillPathTemplateValue || "/skills/:id/preview"
            const previewPath = pathTemplate.replace(":id", skillId)

            turboFrame.src = previewPath
            console.log(`🔄 Загружаем sidebar: ${previewPath}`)

            // Опционально: показываем sidebar, если он скрыт
            this.showSidebar()
        } else {
            console.warn(`⚠️ Turbo Frame с ID "${frameId}" не найден`)
        }
    }

    /**
     * Показать sidebar (если он скрыт)
     */
    showSidebar() {
        const sidebar = document.getElementById("skill-sidebar")
        if (sidebar && sidebar.classList.contains("translate-x-full")) {
            sidebar.classList.remove("translate-x-full")
        }

        const backdrop = document.getElementById("sidebar-backdrop")
        if (backdrop) {
            backdrop.classList.remove("hidden")
        }
    }

    /**
     * Перерисовка графа (можно вызвать из других контроллеров)
     */
    refresh() {
        if (this.cy) {
            this.cy.layout(this.buildLayout()).run()
        }
    }

    /**
     * Центрировать граф
     */
    center() {
        if (this.cy) {
            this.cy.fit()
            this.cy.center()
        }
    }
}
