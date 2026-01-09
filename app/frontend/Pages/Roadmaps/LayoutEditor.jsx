import React, { useCallback, useState } from 'react'
import ReactFlow, {
    Background,
    Controls,
    MiniMap,
    useNodesState,
    useEdgesState,
} from 'reactflow'
import { router } from '@inertiajs/react'
import AppLayout from '../../Layouts/AppLayout'

export default function LayoutEditor({ roadmap, graph }) {
    const [nodes, setNodes, onNodesChange] = useNodesState(graph.nodes)
    const [edges, setEdges, onEdgesChange] = useEdgesState(graph.edges)
    const [saving, setSaving] = useState(false)
    const [message, setMessage] = useState(null)

    const handleSave = useCallback(() => {
        setSaving(true)
        setMessage(null)

        // Собираем текущие позиции всех узлов
        const positions = nodes.reduce((acc, node) => {
            acc[node.id] = { x: Math.round(node.position.x), y: Math.round(node.position.y) }
            return acc
        }, {})

        // Отправляем на сервер через Inertia
        router.patch(`/roadmaps/${roadmap.id}/update_positions`, {
            positions
        }, {
            onSuccess: () => {
                setMessage({ type: 'success', text: 'Позиции успешно сохранены!' })
                setSaving(false)
            },
            onError: (errors) => {
                setMessage({ type: 'error', text: `Ошибка: ${JSON.stringify(errors)}` })
                setSaving(false)
            }
        })
    }, [nodes, roadmap.id])

    return (
        <AppLayout>
            <div className="h-screen flex flex-col">
                {/* Header */}
                <header className="bg-white border-b px-6 py-4 shadow-sm flex items-center justify-between">
                    <div>
                        <h1 className="text-2xl font-bold text-gray-900">
                            Редактор расположения: {roadmap.title}
                        </h1>
                        <p className="text-sm text-gray-600 mt-1">
                            Перетаскивайте узлы мышью и нажмите "Сохранить позиции"
                        </p>
                    </div>

                    <div className="flex items-center gap-3">
                        {message && (
                            <div className={`px-4 py-2 rounded-lg text-sm font-medium ${message.type === 'success'
                                    ? 'bg-green-100 text-green-800'
                                    : 'bg-red-100 text-red-800'
                                }`}>
                                {message.text}
                            </div>
                        )}

                        <button
                            onClick={handleSave}
                            disabled={saving}
                            className="bg-indigo-600 text-white px-6 py-3 rounded-lg hover:bg-indigo-700 disabled:bg-gray-400 disabled:cursor-not-allowed transition font-semibold shadow-sm flex items-center gap-2"
                        >
                            {saving ? (
                                <>
                                    <svg className="animate-spin h-5 w-5" fill="none" viewBox="0 0 24 24">
                                        <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4"></circle>
                                        <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                                    </svg>
                                    Сохранение...
                                </>
                            ) : (
                                <>
                                    <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M8 7H5a2 2 0 00-2 2v9a2 2 0 002 2h14a2 2 0 002-2V9a2 2 0 00-2-2h-3m-1 4l-3 3m0 0l-3-3m3 3V4" />
                                    </svg>
                                    Сохранить позиции
                                </>
                            )}
                        </button>
                    </div>
                </header>

                {/* React Flow Editor */}
                <div className="flex-1 bg-gray-50">
                    <ReactFlow
                        nodes={nodes}
                        edges={edges}
                        onNodesChange={onNodesChange}
                        onEdgesChange={onEdgesChange}
                        fitView
                        minZoom={0.1}
                        maxZoom={2}
                        nodesDraggable={true}
                        nodesConnectable={false}
                        elementsSelectable={true}
                    >
                        <Background color="#e5e7eb" gap={16} />
                        <Controls />
                        <MiniMap />
                    </ReactFlow>
                </div>

                {/* Info Panel */}
                <div className="bg-indigo-50 border-t border-indigo-200 px-6 py-3">
                    <div className="flex items-center gap-2 text-sm text-indigo-800">
                        <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
                        </svg>
                        <span>
                            <strong>Совет:</strong> Используйте колёсико мыши для зума, зажмите Shift+колёсико для панорамирования
                        </span>
                    </div>
                </div>
            </div>
        </AppLayout>
    )
}
