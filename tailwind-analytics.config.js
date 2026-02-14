/**
 * Tailwind CSS Configuration for Analytics Dashboard (Dark Mode)
 * Uses the superdesign color palette with oklch() support
 */

module.exports = {
  darkMode: 'class',
  content: [
    './src/**/*.{html,js,jsx,ts,tsx}',
    './index.html',
  ],
  theme: {
    extend: {
      fontFamily: {
        sans: ['Inter', 'system-ui', '-apple-system', 'sans-serif'],
        mono: ['JetBrains Mono', 'Fira Code', 'monospace'],
        display: ['Outfit', 'sans-serif'],
      },
      colors: {
        // Base colors (using oklch for modern precision)
        background: {
          DEFAULT: 'oklch(0.11 0.006 264.7)',
          elevated: 'oklch(0.14 0.007 264.7)',
          surface: 'oklch(0.17 0.008 264.7)',
          hover: 'oklch(0.20 0.009 264.7)',
        },
        foreground: {
          DEFAULT: 'oklch(0.98 0 0)',
          muted: 'oklch(0.70 0.01 264.7)',
          subtle: 'oklch(0.50 0.01 264.7)',
        },
        // Primary color
        primary: {
          DEFAULT: 'oklch(0.65 0.25 278)',
          hover: 'oklch(0.70 0.25 278)',
          active: 'oklch(0.60 0.25 278)',
          foreground: 'oklch(0.99 0 0)',
        },
        // Semantic colors
        success: {
          DEFAULT: 'oklch(0.65 0.20 145)',
          bg: 'oklch(0.65 0.20 145 / 0.15)',
          border: 'oklch(0.65 0.20 145 / 0.4)',
        },
        warning: {
          DEFAULT: 'oklch(0.75 0.18 75)',
          bg: 'oklch(0.75 0.18 75 / 0.15)',
          border: 'oklch(0.75 0.18 75 / 0.4)',
        },
        error: {
          DEFAULT: 'oklch(0.60 0.22 25)',
          bg: 'oklch(0.60 0.22 25 / 0.15)',
          border: 'oklch(0.60 0.22 25 / 0.4)',
        },
        info: {
          DEFAULT: 'oklch(0.65 0.18 230)',
          bg: 'oklch(0.65 0.18 230 / 0.15)',
          border: 'oklch(0.65 0.18 230 / 0.4)',
        },
        // Chart colors for data visualization
        chart: {
          1: 'oklch(0.65 0.25 278)',   // Indigo
          2: 'oklch(0.65 0.22 145)',   // Emerald
          3: 'oklch(0.70 0.18 35)',    // Orange
          4: 'oklch(0.68 0.24 320)',   // Pink
          5: 'oklch(0.65 0.20 200)',   // Blue
          6: 'oklch(0.72 0.18 75)',    // Amber
        },
        // Borders
        border: {
          DEFAULT: 'oklch(0.25 0.008 264.7)',
          subtle: 'oklch(0.22 0.007 264.7)',
          focus: 'oklch(0.65 0.25 278)',
        },
      },
      boxShadow: {
        'subtle': '0 1px 2px oklch(0 0 0 / 0.3)',
        'medium': '0 4px 6px -1px oklch(0 0 0 / 0.4), 0 2px 4px -2px oklch(0 0 0 / 0.3)',
        'large': '0 10px 15px -3px oklch(0 0 0 / 0.5), 0 4px 6px -4px oklch(0 0 0 / 0.4)',
        'extra': '0 20px 25px -5px oklch(0 0 0 / 0.6), 0 8px 10px -6px oklch(0 0 0 / 0.5)',
      },
      borderRadius: {
        'sm': '0.375rem',   // 6px
        'md': '0.5rem',     // 8px
        'lg': '0.75rem',    // 12px
        'xl': '1rem',       // 16px
      },
      transitionDuration: {
        'fast': '150ms',
        'base': '200ms',
        'slow': '300ms',
      },
      transitionTimingFunction: {
        'ease-out': 'ease-out',
      },
      animation: {
        'fade-in': 'fadeIn 300ms ease-out',
        'slide-up': 'slideUp 350ms ease-out',
        'pulse-slow': 'pulse 3s cubic-bezier(0.4, 0, 0.6, 1) infinite',
      },
      keyframes: {
        fadeIn: {
          '0%': { opacity: '0' },
          '100%': { opacity: '1' },
        },
        slideUp: {
          '0%': { transform: 'translateY(20px)', opacity: '0' },
          '100%': { transform: 'translateY(0)', opacity: '1' },
        },
      },
    },
  },
  plugins: [],
};
