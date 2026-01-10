import React from 'react'
import ReactMarkdown from 'react-markdown'
import remarkGfm from 'remark-gfm'

export default function Sidebar({ skill, isOpen, onClose, authenticated }) {
    if (!skill) return null

    return (
        <>
            {/* Backdrop - затемнение фона */}
            {isOpen && (
                <div
                    className="fixed inset-0 bg-black/50 z-40"
                    onClick={onClose}
                />
            )}

            {/* Sidebar панель */}
            <aside
                className={`fixed top-0 right-0 h-full w-full sm:w-[480px] bg-white shadow-2xl z-50 transform transition-transform duration-300 ${isOpen ? 'translate-x-0' : 'translate-x-full'
                    } flex flex-col`}
            >
                {/* Header */}
                <div className="flex items-center justify-between p-6 border-b">
                    <h2 className="text-2xl font-bold text-gray-900">{skill.label}</h2>
                    <button
                        onClick={onClose}
                        className="text-gray-400 hover:text-gray-600 transition"
                        aria-label="Закрыть"
                    >
                        <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
                        </svg>
                    </button>
                </div>

                {/* Content - прокручиваемая область */}
                <div className="flex-1 overflow-y-auto p-6">
                    {/* Метаданные навыка */}
                    <div className="mb-6 space-y-3">
                        <div className="flex items-center gap-2 text-sm text-gray-600">
                            <span className="font-semibold">Сложность:</span>
                            <div className="flex items-center gap-1">
                                {[...Array(5)].map((_, i) => (
                                    <span
                                        key={i}
                                        className={`w-2 h-2 rounded-full ${i < skill.difficulty ? 'bg-indigo-500' : 'bg-gray-300'
                                            }`}
                                    />
                                ))}
                                <span className="ml-1">{skill.difficulty}/5</span>
                            </div>
                        </div>

                        {skill.estimatedHours && (
                            <div className="flex items-center gap-2 text-sm text-gray-600">
                                <span className="font-semibold">Время изучения:</span>
                                <span>~{skill.estimatedHours} часов</span>
                            </div>
                        )}

                        {skill.category && (
                            <div className="flex items-center gap-2 text-sm text-gray-600">
                                <span className="font-semibold">Категория:</span>
                                <span className="px-2 py-1 bg-indigo-100 text-indigo-700 rounded text-xs font-medium">
                                    {skill.category}
                                </span>
                            </div>
                        )}
                    </div>

                    {/* Markdown контент */}
                    {skill.content ? (
                        <div className="prose prose-sm max-w-none prose-headings:text-gray-900 prose-p:text-gray-700 prose-a:text-indigo-600 prose-strong:text-gray-900">
                            <ReactMarkdown remarkPlugins={[remarkGfm]}>
                                {skill.content}
                            </ReactMarkdown>
                        </div>
                    ) : (
                        <div className="text-center py-8">
                            <svg className="w-16 h-16 mx-auto mb-4 text-gray-300" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                            </svg>
                            <p className="text-gray-400 italic">Описание будет добавлено позже</p>
                        </div>
                    )}
                </div>

                {/* Footer - кнопки действий (если пользователь авторизован) */}
                {authenticated && (
                    <div className="border-t p-6 bg-gray-50">
                        <button className="w-full bg-indigo-600 text-white px-4 py-3 rounded-lg hover:bg-indigo-700 transition font-semibold shadow-sm">
                            Отметить как изученное
                        </button>
                        <p className="text-xs text-gray-500 mt-2 text-center">
                            После подтверждения админом навык будет отмечен как освоенный
                        </p>
                    </div>
                )}
            </aside>
        </>
    )
}
