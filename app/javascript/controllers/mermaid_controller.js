import { Controller } from "@hotwired/stimulus"
import mermaid from "mermaid"

export default class extends Controller {
    static targets = ["chart"]

    async connect() {
        console.log("Mermaid controller connected")
        this.initializeMermaid()
        this.render()
    }

    initializeMermaid() {
        const config = {
            startOnLoad: false,
            theme: 'base',
            securityLevel: 'loose',
            themeVariables: {
                primaryColor: '#3b82f6',
                primaryTextColor: '#fff',
                primaryBorderColor: '#1d4ed8',
                lineColor: '#64748b',
                secondaryColor: '#f1f5f9',
                tertiaryColor: '#fff'
            }
        }
        console.log("Initializing Mermaid with:", config)
        mermaid.initialize(config)

        // Define the click handler globally so Mermaid can find it
        window.handleNodeClick = (nodeId) => {
            this.handleNodeClick(nodeId)
        }
    }

    async render() {
        const element = this.chartTarget
        const graphDefinition = element.textContent.trim()
        if (!graphDefinition) return

        try {
            // Clear the element before rendering
            const { svg } = await mermaid.render('mermaid-svg-' + Math.random().toString(36).substr(2, 9), graphDefinition)
            element.innerHTML = svg

            // Fallback: manually attach click listeners if Mermaid fails to bind them
            element.querySelectorAll('.node').forEach(node => {
                if (node.textContent.includes('Modbus')) {
                    node.style.cursor = 'pointer'
                    node.addEventListener('click', () => {
                        console.log("Manual fallback click on Modbus")
                        this.handleNodeClick('C1')
                    })
                }
            })
        } catch (error) {
            console.error("Mermaid rendering error:", error)
        }
    }

    handleNodeClick(nodeId) {
        console.log("handleNodeClick called with:", nodeId)
        if (nodeId === 'C1') {
            console.log("C1 node recognized, dispatching detail...")
            const detail = {
                title: 'Modbus RTU/TCP',
                description: 'Modbus — это открытый коммуникационный протокол, основанный на архитектуре клиент-сервер. Он стал стандартом де-факто в промышленности благодаря своей простоте и надежности. RTU используется в последовательных линиях (RS-485/232), а TCP — в сетях Ethernet.',
                links: [
                    { label: 'Официальный сайт Modbus.org', url: 'https://modbus.org/' },
                    { label: 'Руководство для начинающих', url: '#' },
                    { label: 'Разбор кадров протокола (YouTube)', url: '#' }
                ]
            }

            // Emit event to be caught by drawer controller
            this.dispatch("node-click", { detail })
        }
    }
}
