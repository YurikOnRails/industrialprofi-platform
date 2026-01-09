import React from 'react'
import { Link } from '@inertiajs/react'
import AppLayout from '../../Layouts/AppLayout'

export default function Catalog({ roadmaps }) {
    return (
        <AppLayout>
            <div className="min-h-screen bg-gray-50 py-12">
                <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
                    {/* Header */}
                    <div className="text-center mb-12">
                        <h1 className="text-4xl font-black text-gray-900 mb-4">
                            Дорожные карты промышленных специалистов
                        </h1>
                        <p className="text-lg text-gray-600 max-w-2xl mx-auto">
                            Выберите профессию и начните свой путь к освоению новых навыков
                        </p>
                    </div>

                    {/* Roadmaps Grid */}
                    <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
                        {roadmaps.map((roadmap) => (
                            <Link
                                key={roadmap.id}
                                href={`/roadmaps/${roadmap.slug}`}
                                className="block"
                            >
                                <div className="bg-white rounded-lg shadow-md hover:shadow-xl transition-shadow p-6 border border-gray-200 h-full">
                                    <h2 className="text-2xl font-bold text-gray-900 mb-3">
                                        {roadmap.title}
                                    </h2>

                                    {roadmap.description && (
                                        <p className="text-gray-600 mb-4 line-clamp-3">
                                            {roadmap.description}
                                        </p>
                                    )}

                                    <div className="flex items-center gap-4 text-sm text-gray-500 mt-4 pt-4 border-t">
                                        <div className="flex items-center gap-1">
                                            <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2" />
                                            </svg>
                                            <span>{roadmap.skillsCount} навыков</span>
                                        </div>
                                        <div className="flex items-center gap-1">
                                            <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 11H5m14 0a2 2 0 012 2v6a2 2 0 01-2 2H5a2 2 0 01-2-2v-6a2 2 0 012-2m14 0V9a2 2 0 00-2-2M5 11V9a2 2 0 012-2m0 0V5a2 2 0 012-2h6a2 2 0 012 2v2M7 7h10" />
                                            </svg>
                                            <span>{roadmap.topicsCount} разделов</span>
                                        </div>
                                    </div>
                                </div>
                            </Link>
                        ))}
                    </div>

                    {/* Empty State */}
                    {roadmaps.length === 0 && (
                        <div className="text-center py-12">
                            <svg className="w-16 h-16 mx-auto mb-4 text-gray-300" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                            </svg>
                            <p className="text-gray-500 text-lg">Дорожные карты пока не созданы</p>
                            <p className="text-gray-400 text-sm mt-2">Свяжитесь с администратором для добавления контента</p>
                        </div>
                    )}
                </div>
            </div>
        </AppLayout>
    )
}
