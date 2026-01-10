import React from 'react'
import { createRoot } from 'react-dom/client'
import { createInertiaApp } from '@inertiajs/react'

// Импорт CSS для Tailwind и React Flow
import './application.css'
// Динамический импорт страниц
const pages = import.meta.glob('../Pages/**/*.jsx', { eager: true })

createInertiaApp({
    resolve: (name) => {
        const page = pages[`../Pages/${name}.jsx`]
        if (!page) {
            throw new Error(`Page not found: ${name}`)
        }
        return page.default
    },
    setup({ el, App, props }) {
        createRoot(el).render(<App {...props} />)
    },
})
