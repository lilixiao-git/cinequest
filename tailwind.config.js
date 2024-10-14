/** @type {import('tailwindcss').Config} */
module.exports = {
  content: [
    './app/**/*.{html.erb,html.haml,html.slim,js,erb}',
    './app/javascript/**/*.{js,jsx,ts,tsx}',
    './app/views/**/*.html.erb',
  ],
  theme: {
    extend: {},
  },
  plugins: [],
}
