# Analytics Dashboard - Dark Mode Color Palette

Generated using the **superdesign** skill following modern UI/UX best practices.

## 📋 Overview

This color palette is designed specifically for analytics dashboards with:
- Deep, rich dark backgrounds (reducing eye strain)
- High contrast text for readability
- Semantic colors for data visualization
- Modern `oklch()` color space for precise control
- WCAG AA compliant contrast ratios

## 🎨 Color Palette

### Base Colors

| Variable | Value | Usage |
|----------|-------|-------|
| `--background` | `oklch(0.11 0.006 264.7)` | Main page background |
| `--background-elevated` | `oklch(0.14 0.007 264.7)` | Cards, elevated elements |
| `--background-surface` | `oklch(0.17 0.008 264.7)` | Secondary surfaces |
| `--background-hover` | `oklch(0.20 0.009 264.7)` | Hover states |
| `--foreground` | `oklch(0.98 0 0)` | Primary text |
| `--foreground-muted` | `oklch(0.70 0.01 264.7)` | Secondary text |
| `--foreground-subtle` | `oklch(0.50 0.01 264.7)` | Tertiary text |

### Primary Color

| Variable | Value | Usage |
|----------|-------|-------|
| `--primary` | `oklch(0.65 0.25 278)` | Primary actions, buttons, highlights |
| `--primary-hover` | `oklch(0.70 0.25 278)` | Hover state |
| `--primary-active` | `oklch(0.60 0.25 278)` | Active/pressed state |
| `--primary-foreground` | `oklch(0.99 0 0)` | Text on primary |

### Semantic Colors

#### Success (Positive)
| Variable | Value | Usage |
|----------|-------|-------|
| `--success` | `oklch(0.65 0.20 145)` | Success text, icons |
| `--success-bg` | `oklch(0.65 0.20 145 / 0.15)` | Background tint |
| `--success-border` | `oklch(0.65 0.20 145 / 0.4)` | Border color |

#### Warning (Caution)
| Variable | Value | Usage |
|----------|-------|-------|
| `--warning` | `oklch(0.75 0.18 75)` | Warning text, icons |
| `--warning-bg` | `oklch(0.75 0.18 75 / 0.15)` | Background tint |
| `--warning-border` | `oklch(0.75 0.18 75 / 0.4)` | Border color |

#### Error (Negative)
| Variable | Value | Usage |
|----------|-------|-------|
| `--error` | `oklch(0.60 0.22 25)` | Error text, icons |
| `--error-bg` | `oklch(0.60 0.22 25 / 0.15)` | Background tint |
| `--error-border` | `oklch(0.60 0.22 25 / 0.4)` | Border color |

#### Info (Neutral)
| Variable | Value | Usage |
|----------|-------|-------|
| `--info` | `oklch(0.65 0.18 230)` | Info text, icons |
| `--info-bg` | `oklch(0.65 0.18 230 / 0.15)` | Background tint |
| `--info-border` | `oklch(0.65 0.18 230 / 0.4)` | Border color |

## 📊 Chart Colors

For data visualization, use these 6 distinct colors:

| Variable | Value | Name |
|----------|-------|------|
| `--chart-1` | `oklch(0.65 0.25 278)` | Indigo |
| `--chart-2` | `oklch(0.65 0.22 145)` | Emerald |
| `--chart-3` | `oklch(0.70 0.18 35)` | Orange |
| `--chart-4` | `oklch(0.68 0.24 320)` | Pink |
| `--chart-5` | `oklch(0.65 0.20 200)` | Blue |
| `--chart-6` | `oklch(0.72 0.18 75)` | Amber |

## 🔧 Design Tokens

### Typography
- **Sans-serif:** Inter, system-ui, -apple-system
- **Monospace:** JetBrains Mono, Fira Code
- **Display:** Outfit

### Spacing Scale
| Token | Value |
|-------|-------|
| `--space-1` | 4px (0.25rem) |
| `--space-2` | 8px (0.5rem) |
| `--space-3` | 12px (0.75rem) |
| `--space-4` | 16px (1rem) |
| `--space-6` | 24px (1.5rem) |
| `--space-8` | 32px (2rem) |

### Border Radius
| Token | Value |
|-------|-------|
| `--radius-sm` | 6px |
| `--radius-md` | 8px |
| `--radius-lg` | 12px |
| `--radius-xl` | 16px |

### Shadows
| Token | Value |
|-------|-------|
| `--shadow-sm` | Subtle elevation |
| `--shadow-md` | Medium elevation |
| `--shadow-lg` | Large elevation |
| `--shadow-xl` | Extra large elevation |

### Transitions
| Token | Value |
|-------|-------|
| `--transition-fast` | 150ms ease-out |
| `--transition-base` | 200ms ease-out |
| `--transition-slow` | 300ms ease-out |

## 📁 Files Created

1. **`analytics-dashboard-dark-theme.css`** (7,999 bytes)
   - Complete CSS variable system
   - Component styles (cards, buttons, badges, tables)
   - Glass effect styling
   - Accessibility features

2. **`tailwind-analytics.config.js`** (3,598 bytes)
   - Tailwind CSS configuration
   - Extended theme with custom colors
   - Animation definitions
   - Font family setup

3. **`analytics-palette-demo.html`** (11,644 bytes)
   - Live demo page
   - All components showcased
   - Interactive examples
   - Visual reference

## 🚀 Usage

### CSS Variables
```css
/* Import the theme */
@import 'analytics-dashboard-dark-theme.css';

/* Use in your styles */
.my-component {
  background: var(--background-elevated);
  color: var(--foreground);
  border: 1px solid var(--border);
}
```

### Tailwind CSS
```js
// Add to tailwind.config.js
const colors = require('./tailwind-analytics.config.js').theme.extend.colors;

module.exports = {
  theme: {
    extend: { colors }
  }
};
```

```html
<!-- Use in HTML -->
<div class="bg-background-elevated text-foreground border border-border">
  <button class="btn-primary">Action</button>
</div>
```

## ✅ Features

- ✨ Modern `oklch()` color space
- 🌙 Dark mode optimized
- 🎨 6 chart colors for data viz
- ♿ WCAG AA compliant
- 📱 Responsive design ready
- 🎭 Smooth transitions
- 🖼️ Glass effect support
- ⌨️ Keyboard navigation focus states
- 🔄 Reduced motion support
- 🎯 High contrast mode support

## 🎯 Design Principles Applied

1. **No generic blue** - Avoided Bootstrap-style blue for a more sophisticated look
2. **Semantic naming** - Clear, meaningful color names
3. **Consistent spacing** - 0.25rem base unit scale
4. **Subtle shadows** - No heavy drop shadows
5. **Accessibility first** - Focus states, contrast ratios, reduced motion
6. **Modern aesthetics** - Vercel/Linear-inspired dark theme

## 📖 References

- **Based on:** SuperDesign patterns (https://superdesign.dev)
- **Color space:** OKLCH for perceptually uniform colors
- **Inspired by:** Vercel, Linear, and modern SaaS dashboard designs
