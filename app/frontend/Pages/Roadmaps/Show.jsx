import React, { useState, useCallback, useEffect } from 'react'
import ReactFlow, {
    MiniMap,
    Controls,
    Background,
    useNodesState,
    useEdgesState,
} from 'reactflow'
import 'reactflow/dist/style.css'
import AppLayout from '../../Layouts/AppLayout'
import Sidebar from '../../Components/Roadmap/Sidebar'
import CustomNode from '../../Components/Roadmap/CustomNode'

const nodeTypes = {
    custom: CustomNode,
}

export default function Show({ roadmap, graph, userProgress, authenticated, highlightSkillKey }) {
    // Инициализация узлов с данными прогресса пользователя
    const [nodes, setNodes, onNodesChange] = useNodesState(
        graph.nodes.map(node => ({
            ...node,
            data: {
                ...node.data,
                // Добавляем статус прогресса к узлу
                progress: userProgress[node.id] || null,
            }
        }))
    )

    const [edges, setEdges, onEdgesChange] = useEdgesState(graph.edges)
    const [selectedSkill, setSelectedSkill] = useState(null)
    const [sidebarOpen, setSidebarOpen] = useState(false)

    // Обработка клика на узел
    const onNodeClick = useCallback((event, node) => {
        setSelectedSkill(node.data)
        setSidebarOpen(true)

        // Обновляем URL без перезагрузки (глубокие ссылки)
        const url = new URL(window.location)
        url.searchParams.set('skill', node.id)
        window.history.pushState({}, '', url)
    }, [])

    // Поддержка глубоких ссылок: автоматически открыть навык из URL
    useEffect(() => {
        if (highlightSkillKey) {
            const node = nodes.find(n => n.id === highlightSkillKey)
            if (node) {
                onNodeClick(null, node)
            }
        }
    }, [highlightSkillKey, nodes, onNodeClick])

    const closeSidebar = () => {
        setSidebarOpen(false)

        // Убираем параметр skill из URL
        const url = new URL(window.location)
        url.searchParams.delete('skill')
        window.history.pushState({}, '', url)
    }

    return (
        <AppLayout>
            <div className="h-screen flex flex-col">
                {/* Header */}
                <header className="bg-white border-b px-6 py-4 shadow-sm">
                    <div className="max-w-7xl mx-auto">
                        <h1 className="text-3xl font-bold text-gray-900">{roadmap.title}</h1>
                        {roadmap.description && (
                            <p className="text-gray-600 mt-1">{roadmap.description}</p>
                        )}
                    </div>
                </header>

                {/* React Flow Canvas */}
                <div className="flex-1 bg-gray-50">
                    <ReactFlow
                        nodes={nodes}
                        edges={edges}
                        onNodesChange={onNodesChange}
                        onEdgesChange={onEdgesChange}
                        onNodeClick={onNodeClick}
                        nodeTypes={nodeTypes}
                        fitView
                        minZoom={0.1}
                        maxZoom={2}
                    >
                        <Background color="#e5e7eb" gap={16} />
                        <Controls />
                        <MiniMap
                            nodeColor={(node) => {
                                const progress = node.data.progress
                                if (!progress) return '#fef3c7' // yellow-100

                                switch (progress.status) {
                                    case 'completed':
                                        return '#d1fae5' // green-100
                                    case 'in_progress':
                                        return '#dbeafe' // blue-100
                                    case 'submitted':
                                        return '#fed7aa' // orange-100
                                    default:
                                        return '#f3f4f6' // gray-100
                                }
                            }}
                        />
                    </ReactFlow>
                </div>

                {/* Sidebar для деталей навыка */}
                <Sidebar
                    skill={selectedSkill}
                    isOpen={sidebarOpen}
                    onClose={closeSidebar}
                    authenticated={authenticated}
                />
            </div>
        </AppLayout>
    )
}
