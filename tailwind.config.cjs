/** @type {import('tailwindcss').Config} */
module.exports = {
    content: [
        './app/frontend/**/*.{js,jsx,ts,tsx}',
        './app/views/**/*.{html,erb}',
    ],
    theme: {
        extend: {
            fontFamily: {
                sans: ['Inter', 'system-ui', 'sans-serif'],
            },
        },
    },
    plugins: [],
}
