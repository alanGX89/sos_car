export default {
  content: ['./index.html', './src/**/*.{js,jsx}'],
  theme: {
    extend: {
      colors: {
        // Paleta SOS Car — verde automotriz + carbón
        'green-dark':    '#1B5E20',
        'green-primary': '#2E7D32',
        'green-medium':  '#43A047',
        'green-light':   '#81C784',
        'green-surface': '#E8F5E9',
        'charcoal':      '#1C1C1E',
        'dark-slate':    '#263238',
        'dark-gray':     '#37474F',
      },
      fontFamily: {
        sans: ['Inter', 'system-ui', 'sans-serif'],
        display: ['Poppins', 'system-ui', 'sans-serif'],
      },
    },
  },
  plugins: [],
};
