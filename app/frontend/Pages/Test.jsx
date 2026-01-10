import React from 'react'

export default function Test() {
    return (
        <div style={{ padding: '40px', fontFamily: 'Arial' }}>
            <h1 style={{ color: 'green' }}>✅ React + Inertia работает!</h1>
            <p>Если вы видите это сообщение, то:</p>
            <ul>
                <li>✅ Vite dev server запущен</li>
                <li>✅ Rails сервер работает</li>
                <li>✅ Inertia.js настроен правильно</li>
                <li>✅ React компоненты загружаются</li>
            </ul>
        </div>
    )
}
