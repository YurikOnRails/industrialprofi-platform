import { Controller } from "@hotwired/stimulus"
import cytoscape from "cytoscape"

/**
 * Cytoscape Graph Controller — Modern SaaS UI
 * 
 * Интерактивный граф дорожной карты с выезжающим slide-over sidebar.
 * Стилизация: Tailwind UI aesthetic (white cards, soft shadows, Inter font)
 * 
 * @example
 *   <div data-controller="cytoscape-graph"
 *        data-cytoscape-graph-elements-value='{"nodes":[],"edges":[]}'
 *        data-cytoscape-graph-skill-path-template-value="/skills/:id/preview">
 *     <div data-cytoscape-graph-target="container" class="w-full h-full"></div>
 *   </div>
 */
export default class extends Controller {
    static targets = ["container", "sidebar", "sidebarContent", "sidebarBackdrop"]

    static values = {
        elements: Object,
        skillPathTemplate: String
    }

    // ═══════════════════════════════════════════════════════════════
    // Tailwind UI Color Palette (HEX коды)
    // ═══════════════════════════════════════════════════════════════
    static colors = {
        // Base
        white: "#ffffff",
        // Slate (серые)
        slate50: "#f8fafc",
        slate100: "#f1f5f9",
        slate200: "#e2e8f0",
        slate300: "#cbd5e1",
        slate400: "#94a3b8",
        slate500: "#64748b",
        slate600: "#475569",
        slate700: "#334155",
        slate800: "#1e293b",
        slate900: "#0f172a",
        // Indigo (акцент)
        indigo50: "#eef2ff",
        indigo100: "#e0e7ff",
        indigo500: "#6366f1",
        indigo600: "#4f46e5",
        // Emerald (успех/verified)
        emerald50: "#ecfdf5",
        emerald100: "#d1fae5",
        emerald500: "#10b981",
        emerald600: "#059669",
        // Amber (pending)
        amber50: "#fffbeb",
        amber100: "#fef3c7",
        amber500: "#f59e0b",
        // Blue (in progress)
        blue50: "#eff6ff",
        blue500: "#3b82f6"
    }

    connect() {
        console.log("🎨 Cytoscape Graph (Modern UI) подключен")
        this.initializeCytoscape()
    }

    disconnect() {
        if (this.cy) {
            this.cy.destroy()
        }
    }

    // ═══════════════════════════════════════════════════════════════
    // ИНИЦИАЛИЗАЦИЯ CYTOSCAPE
    // ═══════════════════════════════════════════════════════════════
    async initializeCytoscape() {
        const elements = this.elementsValue || { nodes: [], edges: [] }

        if (elements.nodes.length === 0) {
            console.warn("⚠️ Нет узлов для отображения")
            return
        }

        // Пробуем загрузить dagre
        let layoutName = "breadthfirst"
        try {
            await this.loadDagreLayout()
            layoutName = "dagre"
        } catch (e) {
            console.warn("⚠️ Dagre недоступен:", e.message)
        }

        this.cy = cytoscape({
            container: this.containerTarget,
            elements: [...elements.nodes, ...elements.edges],
            style: this.buildModernStyles(),
            layout: this.buildLayout(layoutName),
            minZoom: 0.3,
            maxZoom: 2.5,
            wheelSensitivity: 0.2,
            boxSelectionEnabled: false,
            autounselectify: true
        })

        this.element.__cy = this.cy
        this.bindEvents()

        console.log(`📊 Граф: ${elements.nodes.length} узлов, ${elements.edges.length} связей`)
    }

    // ═══════════════════════════════════════════════════════════════
    // MODERN TAILWIND UI СТИЛИ
    // ═══════════════════════════════════════════════════════════════
    buildModernStyles() {
        const c = this.constructor.colors

        return [
            // ─── КАТЕГОРИИ (Parent/Group Nodes) ─────────────────────────
            {
                selector: "node[type = 'category']",
                style: {
                    "label": "data(label)",
                    "shape": "round-rectangle",
                    "background-color": c.slate50,
                    "background-opacity": 0.8,
                    "border-width": 2,
                    "border-style": "dashed",
                    "border-color": c.slate300,
                    "text-valign": "top",
                    "text-halign": "center",
                    "text-margin-y": -12,
                    "font-size": "11px",
                    "font-weight": "700",
                    "font-family": "Inter, system-ui, sans-serif",
                    "text-transform": "uppercase",
                    "color": c.slate500,
                    "letter-spacing": "0.05em",
                    "padding": "30px",
                    "compound-sizing-wrt-labels": "include"
                }
            },

            // ─── УЗЛЫ НАВЫКОВ (Skill Cards) ─────────────────────────────
            {
                selector: "node[type = 'skill']",
                style: {
                    "label": "data(label)",
                    "shape": "round-rectangle",
                    "width": "200px",
                    "height": "60px",
                    // Карточка с белым фоном
                    "background-color": c.white,
                    "background-opacity": 1,
                    // Тень реализуется через overlay эффект border
                    "border-width": 1,
                    "border-color": c.slate200,
                    // Типографика
                    "text-valign": "center",
                    "text-halign": "center",
                    "font-size": "14px",
                    "font-weight": "600",
                    "font-family": "Inter, system-ui, sans-serif",
                    "color": c.slate800,
                    "text-wrap": "wrap",
                    "text-max-width": "180px",
                    // Курсор
                    "cursor": "pointer"
                }
            },

            // ─── STATUS: DEFAULT (Доступно) ─────────────────────────────
            {
                selector: "node[type = 'skill'][status = 'default']",
                style: {
                    "background-color": c.white,
                    "border-color": c.slate200,
                    "border-width": 1
                }
            },

            // ─── STATUS: VERIFIED (Подтверждено) ────────────────────────
            {
                selector: "node[type = 'skill'][status = 'verified']",
                style: {
                    "background-color": c.emerald50,
                    "border-color": c.emerald500,
                    "border-width": 2,
                    "color": c.emerald600
                }
            },

            // ─── STATUS: PENDING (На проверке) ──────────────────────────
            {
                selector: "node[type = 'skill'][status = 'pending']",
                style: {
                    "background-color": c.amber50,
                    "border-color": c.amber500,
                    "border-width": 2,
                    "color": c.slate800
                }
            },

            // ─── STATUS: IN_PROGRESS ────────────────────────────────────
            {
                selector: "node[type = 'skill'][status = 'in_progress']",
                style: {
                    "background-color": c.blue50,
                    "border-color": c.blue500,
                    "border-width": 2
                }
            },

            // ─── STATUS: LOCKED (Заблокировано) ─────────────────────────
            {
                selector: "node[type = 'skill'][status = 'locked']",
                style: {
                    "background-color": c.slate100,
                    "border-color": c.slate300,
                    "border-width": 1,
                    "color": c.slate400,
                    "opacity": 0.7
                }
            },

            // ─── HOVER EFFECT ───────────────────────────────────────────
            {
                selector: "node[type = 'skill'].hover",
                style: {
                    "border-color": c.indigo500,
                    "border-width": 2,
                    "background-color": c.indigo50,
                    "z-index": 999
                }
            },

            // ─── SELECTED STATE ─────────────────────────────────────────
            {
                selector: "node[type = 'skill'].selected",
                style: {
                    "border-color": c.indigo600,
                    "border-width": 3,
                    "background-color": c.indigo50
                }
            },

            // ─── СВЯЗИ (Edges) ──────────────────────────────────────────
            {
                selector: "edge",
                style: {
                    "curve-style": "bezier",
                    "width": 2,
                    "line-color": c.slate300,
                    "target-arrow-shape": "triangle",
                    "target-arrow-color": c.slate300,
                    "arrow-scale": 1,
                    "opacity": 0.8
                }
            },

            // ─── СВЯЗИ: RECOMMENDED (Пунктирные) ────────────────────────
            {
                selector: "edge[kind = 'recommended']",
                style: {
                    "line-style": "dashed",
                    "line-dash-pattern": [6, 4],
                    "opacity": 0.5,
                    "line-color": c.slate400,
                    "target-arrow-color": c.slate400
                }
            },

            // ─── СВЯЗИ: От выбранного узла ──────────────────────────────
            {
                selector: "edge.highlighted",
                style: {
                    "line-color": c.indigo500,
                    "target-arrow-color": c.indigo500,
                    "width": 3,
                    "opacity": 1
                }
            }
        ]
    }

    // ═══════════════════════════════════════════════════════════════
    // LAYOUT CONFIGURATION
    // ═══════════════════════════════════════════════════════════════
    buildLayout(name = "breadthfirst") {
        if (name === "dagre") {
            return {
                name: "dagre",
                rankDir: "TB",
                nodeSep: 80,
                rankSep: 100,
                edgeSep: 40,
                padding: 50,
                fit: true,
                animate: true,
                animationDuration: 400,
                spacingFactor: 1.3
            }
        }

        return {
            name: "breadthfirst",
            directed: true,
            padding: 50,
            spacingFactor: 1.75,
            fit: true,
            animate: true,
            animationDuration: 400,
            avoidOverlap: true,
            nodeDimensionsIncludeLabels: true
        }
    }

    // ═══════════════════════════════════════════════════════════════
    // DAGRE LOADER
    // ═══════════════════════════════════════════════════════════════
    async loadDagreLayout() {
        try {
            const dagreModule = await import("dagre")
            window.dagre = dagreModule.default || dagreModule

            const cytoscapeDagre = await import("cytoscape-dagre")
            const registerDagre = cytoscapeDagre.default || cytoscapeDagre

            if (typeof registerDagre === "function") {
                registerDagre(cytoscape)
            }
        } catch (error) {
            if (window.dagre && window.cytoscapeDagre) {
                window.cytoscapeDagre(cytoscape)
            } else {
                throw new Error("Dagre не загружен")
            }
        }
    }

    // ═══════════════════════════════════════════════════════════════
    // EVENT HANDLERS
    // ═══════════════════════════════════════════════════════════════
    bindEvents() {
        // Клик на узел навыка → открыть sidebar
        this.cy.on("tap", "node[type = 'skill']", (event) => {
            this.handleNodeClick(event.target)
        })

        // Клик на фон → закрыть sidebar
        this.cy.on("tap", (event) => {
            if (event.target === this.cy) {
                this.closeSidebar()
            }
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
    }

    // ═══════════════════════════════════════════════════════════════
    // SIDEBAR LOGIC
    // ═══════════════════════════════════════════════════════════════
    async handleNodeClick(node) {
        const skillId = node.data("skillId")
        const label = node.data("label")

        if (!skillId) {
            console.warn("⚠️ У узла нет skillId")
            return
        }

        console.log(`📍 Клик: ${label} (ID: ${skillId})`)

        // Убираем выделение с других узлов
        this.cy.nodes().removeClass("selected")
        node.addClass("selected")

        // Подсвечиваем связи
        this.cy.edges().removeClass("highlighted")
        node.connectedEdges().addClass("highlighted")

        // Открываем sidebar
        this.openSidebar()

        // Загружаем контент
        await this.loadSidebarContent(skillId)
    }

    openSidebar() {
        if (this.hasSidebarTarget) {
            this.sidebarTarget.classList.remove("translate-x-full")
            this.sidebarTarget.classList.add("translate-x-0")
        }
        if (this.hasSidebarBackdropTarget) {
            this.sidebarBackdropTarget.classList.remove("hidden")
        }
    }

    closeSidebar() {
        if (this.hasSidebarTarget) {
            this.sidebarTarget.classList.add("translate-x-full")
            this.sidebarTarget.classList.remove("translate-x-0")
        }
        if (this.hasSidebarBackdropTarget) {
            this.sidebarBackdropTarget.classList.add("hidden")
        }
        // Снимаем выделение
        this.cy?.nodes().removeClass("selected")
        this.cy?.edges().removeClass("highlighted")
    }

    async loadSidebarContent(skillId) {
        const pathTemplate = this.skillPathTemplateValue || "/skills/:id/preview"
        const url = pathTemplate.replace(":id", skillId)

        try {
            // Показываем loading
            if (this.hasSidebarContentTarget) {
                this.sidebarContentTarget.innerHTML = `
                    <div class="flex-1 flex items-center justify-center">
                        <div class="animate-spin rounded-full h-8 w-8 border-b-2 border-indigo-600"></div>
                    </div>
                `
            }

            const response = await fetch(url, {
                headers: {
                    "Accept": "text/html",
                    "X-Requested-With": "XMLHttpRequest"
                }
            })

            if (!response.ok) throw new Error(`HTTP ${response.status}`)

            const html = await response.text()

            if (this.hasSidebarContentTarget) {
                this.sidebarContentTarget.innerHTML = html
            }
        } catch (error) {
            console.error("❌ Ошибка загрузки:", error)
            if (this.hasSidebarContentTarget) {
                this.sidebarContentTarget.innerHTML = `
                    <div class="flex-1 flex flex-col items-center justify-center text-center p-8">
                        <div class="w-12 h-12 bg-red-100 rounded-full flex items-center justify-center mb-4">
                            <svg class="w-6 h-6 text-red-600" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z" />
                            </svg>
                        </div>
                        <p class="text-slate-600">Не удалось загрузить детали навыка</p>
                    </div>
                `
            }
        }
    }

    // ═══════════════════════════════════════════════════════════════
    // PUBLIC API
    // ═══════════════════════════════════════════════════════════════
    zoomIn() {
        this.cy?.zoom(this.cy.zoom() * 1.2)
    }

    zoomOut() {
        this.cy?.zoom(this.cy.zoom() * 0.8)
    }

    fitGraph() {
        this.cy?.fit()
    }

    centerGraph() {
        this.cy?.center()
    }
}
