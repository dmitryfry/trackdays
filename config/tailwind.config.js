/** @type {import('tailwindcss').Config} */
module.exports = {
  darkMode: 'class',
  content: [
    './app/assets/stylesheets/**/*.css',
    './app/assets/javascript/**/*.js',
    './app/views/**/*',
  ],
  theme: {
    extend: {
      colors: {
        'custom-red': '#DA251C',
        'racing-red': {
          DEFAULT: '#E10600',
          dark: '#B30500',
          light: '#FF2E28',
          glow: 'rgba(225, 6, 0, 0.15)',
        },
        'racing-yellow': {
          DEFAULT: '#FDEB07',
          dark: '#D3C400',
          amber: '#F3B23A',
        },
        'racing-slate': {
          950: '#07090E',
          900: '#0B0F17',
          850: '#101622',
          800: '#161F30',
          700: '#233047',
          600: '#384865',
        },
        'racing-light': {
          bg: '#F8F9FC',
          card: '#FFFFFF',
          border: '#E2E8F0',
          muted: '#64748B',
          text: '#0F172A',
        }
      },
      fontFamily: {
        sans: ['Inter', 'system-ui', '-apple-system', 'sans-serif'],
        mono: ['ui-monospace', 'SFMono-Regular', 'Menlo', 'Monaco', 'Consolas', 'monospace'],
      },
      gridTemplateRows: {
        layout: 'auto 1fr auto',
      },
    },
  },
  plugins: [],
}
