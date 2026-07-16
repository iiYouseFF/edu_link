---
name: TeacherHub Premium
colors:
  surface: '#f7f9fb'
  surface-dim: '#d8dadc'
  surface-bright: '#f7f9fb'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f2f4f6'
  surface-container: '#eceef0'
  surface-container-high: '#e6e8ea'
  surface-container-highest: '#e0e3e5'
  on-surface: '#191c1e'
  on-surface-variant: '#3f4850'
  inverse-surface: '#2d3133'
  inverse-on-surface: '#eff1f3'
  outline: '#707881'
  outline-variant: '#bfc7d2'
  surface-tint: '#006398'
  primary: '#006194'
  on-primary: '#ffffff'
  primary-container: '#007bb9'
  on-primary-container: '#fdfcff'
  inverse-primary: '#93ccff'
  secondary: '#712ae2'
  on-secondary: '#ffffff'
  secondary-container: '#8a4cfc'
  on-secondary-container: '#fffbff'
  tertiary: '#006948'
  on-tertiary: '#ffffff'
  tertiary-container: '#00855d'
  on-tertiary-container: '#f5fff7'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#cce5ff'
  primary-fixed-dim: '#93ccff'
  on-primary-fixed: '#001d31'
  on-primary-fixed-variant: '#004b73'
  secondary-fixed: '#eaddff'
  secondary-fixed-dim: '#d2bbff'
  on-secondary-fixed: '#25005a'
  on-secondary-fixed-variant: '#5a00c6'
  tertiary-fixed: '#85f8c4'
  tertiary-fixed-dim: '#68dba9'
  on-tertiary-fixed: '#002114'
  on-tertiary-fixed-variant: '#005137'
  background: '#f7f9fb'
  on-background: '#191c1e'
  surface-variant: '#e0e3e5'
typography:
  display-lg:
    fontFamily: Geist
    fontSize: 48px
    fontWeight: '700'
    lineHeight: '1.1'
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Geist
    fontSize: 32px
    fontWeight: '600'
    lineHeight: '1.2'
    letterSpacing: -0.01em
  headline-lg-mobile:
    fontFamily: Geist
    fontSize: 24px
    fontWeight: '600'
    lineHeight: '1.2'
  title-md:
    fontFamily: Geist
    fontSize: 20px
    fontWeight: '500'
    lineHeight: '1.4'
  body-lg:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: '1.6'
  body-sm:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: '1.5'
  label-caps:
    fontFamily: Geist
    fontSize: 12px
    fontWeight: '600'
    lineHeight: '1'
    letterSpacing: 0.05em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  base: 4px
  xs: 8px
  sm: 12px
  md: 16px
  lg: 24px
  xl: 32px
  2xl: 48px
  3xl: 64px
---

## Brand & Style
The design system for this product is centered on an **Ultra-modern, Clean, and Flat Futuristic** aesthetic. It is tailored for educators who require a high-performance, distraction-free environment that feels both premium and approachable.

The style leverages **Glassmorphism** as a core functional element rather than just a decorative one, using translucent layers and backdrop blurs to maintain a sense of depth and hierarchy without the weight of heavy shadows. The overall mood is "Digital Sanctuary"—a space that feels organized, technologically advanced, and calm.

Key visual principles:
- **Optical Clarity:** High-contrast typography and generous whitespace.
- **Layered Transparency:** Using `backdrop-blur` to create a sophisticated, stacked UI.
- **Precision Accents:** Using vibrant "Cosmic" colors sparingly to draw attention to primary actions and data visualizations.

## Colors
The palette is built on a foundation of "Soft Slate" to reduce eye strain during long grading sessions or lesson planning.

- **Background:** `#F8FAFC` provides a cool, off-white base that feels more modern than pure white.
- **Surfaces:** Containers use a semi-transparent white (`#FFFFFF80`) with a `backdrop-blur-md` effect.
- **Primary (Sky Blue):** Used for navigation, primary buttons, and active states.
- **Secondary (Cosmic Purple):** Used for premium features, student progress highlights, and creative tools.
- **Semantic Colors:** Emerald Green handles "Present/Success" states, while Crimson Red is reserved for "Absent/Urgent" alerts.

## Typography
The system utilizes a dual-font approach to balance technical precision with extreme legibility.

- **Geist** is used for Headlines and Labels. Its geometric, monolinear construction reinforces the futuristic, clean aesthetic. Use tighter letter spacing for large display text.
- **Inter** is used for all body copy and data-heavy tables. Its tall x-height and excellent legibility at small sizes make it ideal for student rosters and gradebooks.
- **Hierarchy:** Maintain high contrast between headlines (SemiBold/Bold) and body text (Regular).

## Layout & Spacing
This design system uses a **Fluid Grid** model with strict 4px increments to maintain alignment across complex dashboards.

- **Desktop:** 12-column grid with 24px gutters. Elements should align to the grid, but glassmorphic cards may "float" with generous padding (32px+) from the screen edges.
- **Tablet:** 8-column grid with 16px gutters.
- **Mobile:** 4-column grid with 16px margins.
- **Rhythm:** Use `lg` (24px) for internal card padding and `xl` (32px) for spacing between major sections.

## Elevation & Depth
Depth is achieved through **Tonal Stacking** and **Backdrop Blurs** rather than traditional heavy shadows.

- **Level 0 (Background):** Solid `#F8FAFC`.
- **Level 1 (Cards):** White (`#FFFFFF80`) with `backdrop-blur-md`. These feature a very thin 1px border (`#E2E8F0`) and a soft, high-diffusion drop shadow (0px 4px 20px rgba(0,0,0,0.04)).
- **Level 2 (Popovers/Modals):** Pure white (`#FFFFFF`) with a slightly stronger shadow (0px 10px 30px rgba(0,0,0,0.08)) to indicate interaction priority.
- **Interactive Depth:** Buttons should feel "flat" but transition to a subtle inner glow or slight scale-down (0.98x) on click to maintain the tactile futurism.

## Shapes
The shape language is precise and intentional, balancing the "sharp" feel of modern tech with the user-friendliness of education tools.

- **Cards/Containers:** Fixed at **12px**. This provides a distinct containerized feel that isn't overly organic.
- **Buttons/Inputs:** Fixed at **8px**. A tighter radius for interactive elements makes them feel more "clickable" and distinct from layout containers.
- **Chips/Badges:** Use a full pill-shape (999px) for status indicators to differentiate them from functional buttons.

## Components
- **Buttons:** 
  - *Primary:* Sky Blue background, white text, 8px radius. 
  - *Secondary:* Transparent background, Sky Blue 1px border, 8px radius.
- **Cards:** Glassmorphic white (`#FFFFFF80`), `backdrop-blur-md`, 12px radius, 1px `#E2E8F0` border. Use for student profiles, class modules, and grade summaries.
- **Input Fields:** Flat off-white background (`#F1F5F9`) with 8px radius. On focus, transition to a Sky Blue 1px border.
- **Status Chips:** 
  - *Present:* Emerald Green background (10% opacity) with Emerald Green text.
  - *Absent:* Crimson Red background (10% opacity) with Crimson Red text.
- **Navigation:** Vertical sidebar using a very light blur and thin right-hand border. Active items use a Sky Blue "indicator line" (4px width) on the left.
- **Data Tables:** Zebra striping is discouraged. Use thin horizontal dividers (`#F1F5F9`) and Geist SemiBold for column headers in `label-caps` style.