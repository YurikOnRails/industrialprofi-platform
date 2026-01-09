import React from 'react'
import { Link, usePage } from '@inertiajs/react'

export default function AppLayout({ children }) {
    const { current_user, app_name } = usePage().props

    return (
        <div className="min-h-screen bg-gray-50">
            {/* Header */}
            <header className="bg-white border-b border-gray-200">
                <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
                    <div className="flex h-16 items-center justify-between">
                        {/* Logo */}
                        <Link href="/" className="flex items-center gap-2">
                            <div className="bg-indigo-600 p-1.5 rounded-lg">
                                <svg xmlns="http://www.w3.org/2000/svg" className="h-5 w-5 text-white" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5M9 7h1m-1 4h1m4-4h1m-1 4h1m-5 10v-5a1 1 0 011-1h2a1 1 0 011 1v5m-4 0h4" />
                                </svg>
                            </div>
                            <span className="text-lg font-black text-gray-900">
                                industrial<span className="text-indigo-600">PROFI</span>
                            </span>
                        </Link>

                        {/* Navigation */}
                        <nav className="hidden md:flex items-center gap-6 text-sm font-semibold">
                            <Link
                                href="/"
                                className="text-gray-600 hover:text-indigo-600 transition"
                            >
                                Главная
                            </Link>
                            <Link
                                href="/roadmaps/catalog"
                                className="text-gray-600 hover:text-indigo-600 transition"
                            >
                                Дорожные карты
                            </Link>

                            {current_user?.super_admin && (
                                <a
                                    href="/avo"
                                    className="text-gray-600 hover:text-indigo-600 transition"
                                >
                                    Админка
                                </a>
                            )}
                        </nav>

                        {/* Auth Buttons */}
                        <div className="flex items-center gap-3">
                            {current_user ? (
                                <form action="/session" method="post">
                                    <input type="hidden" name="_method" value="delete" />
                                    <button
                                        type="submit"
                                        className="text-sm font-semibold px-4 py-2 rounded-lg bg-gray-100 hover:bg-gray-200 transition"
                                    >
                                        Выход
                                    </button>
                                </form>
                            ) : (
                                <Link
                                    href="/session/new"
                                    className="text-sm font-semibold text-gray-600 hover:text-indigo-600 transition"
                                >
                                    Войти
                                </Link>
                            )}
                        </div>
                    </div>
                </div>
            </header>

            {/* Flash Messages */}
            {usePage().props.flash?.notice && (
                <div className="bg-green-50 border-l-4 border-green-400 p-4">
                    <p className="text-green-700">{usePage().props.flash.notice}</p>
                </div>
            )}
            {usePage().props.flash?.alert && (
                <div className="bg-red-50 border-l-4 border-red-400 p-4">
                    <p className="text-red-700">{usePage().props.flash.alert}</p>
                </div>
            )}

            {/* Main Content */}
            <main>{children}</main>
        </div>
    )
}
