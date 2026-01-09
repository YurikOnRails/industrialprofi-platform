import React, { memo } from 'react'
import { Handle, Position } from 'reactflow'

const CustomNode = ({ data }) => {
    // Определяем цвет узла на основе прогресса пользователя
    const getNodeStyle = () => {
        if (!data.progress) {
            // Нет прогресса - желтый (default)
            return 'bg-yellow-100 border-yellow-400'
        }

        switch (data.progress.status) {
            case 'completed':
                return 'bg-green-100 border-green-500'
            case 'in_progress':
                return 'bg-blue-100 border-blue-400'
            case 'submitted':
                return 'bg-orange-100 border-orange-400'
            default:
                return 'bg-gray-100 border-gray-300'
        }
    }

    return (
        <div className={`px-4 py-2 shadow-md rounded-md border-2 ${getNodeStyle()} min-w-[150px] hover:shadow-lg transition-shadow cursor-pointer`}>
            <Handle
                type="target"
                position={Position.Top}
                className="w-2 h-2 bg-indigo-500"
            />

            <div className="flex items-center gap-2">
                {/* Иконка статуса */}
                {data.progress?.status === 'completed' && (
                    <span className="text-green-600 font-bold">✓</span>
                )}
                {data.progress?.status === 'in_progress' && (
                    <span className="text-blue-600">◐</span>
                )}
                {data.progress?.status === 'submitted' && (
                    <span className="text-orange-600">⏳</span>
                )}

                {/* Название навыка */}
                <div className="font-semibold text-sm text-gray-900">{data.label}</div>
            </div>

            {/* Категория/Topic */}
            {data.topicTitle && (
                <div className="text-xs text-gray-500 mt-1">{data.topicTitle}</div>
            )}

            {/* Сложность (точки) */}
            <div className="flex items-center gap-1 mt-1">
                {[...Array(5)].map((_, i) => (
                    <span
                        key={i}
                        className={`w-1.5 h-1.5 rounded-full ${i < data.difficulty ? 'bg-indigo-500' : 'bg-gray-300'
                            }`}
                    />
                ))}
            </div>

            {/* Время изучения */}
            {data.estimatedHours && (
                <div className="text-xs text-gray-500 mt-1">
                    ~{data.estimatedHours}ч
                </div>
            )}

            <Handle
                type="source"
                position={Position.Bottom}
                className="w-2 h-2 bg-indigo-500"
            />
        </div>
    )
}

export default memo(CustomNode)
