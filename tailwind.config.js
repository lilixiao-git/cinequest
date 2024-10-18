/** @type {import('tailwindcss').Config} */
module.exports = {
  content: [
    './app/**/*.{html.erb,html.haml,html.slim,js,erb}',
    './app/javascript/**/*.{js,jsx,ts,tsx}',
    './app/views/**/*.html.erb',
  ],
  darkMode: 'selector',

  purge: [
    './app/views/**/*.html.erb',
    './app/helpers/**/*.rb',
    './app/javascript/**/*.js',
  ],

  theme: {
    extend: {
      width: {
        '50px': '50px',
      },
      height: {
        '50px': '50px',
      },
    },
  },
  plugins: [],
}
