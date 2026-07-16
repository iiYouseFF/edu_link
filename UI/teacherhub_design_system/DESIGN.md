---
name: TeacherHub Design System
colors:
  surface: '#051424'
  surface-dim: '#051424'
  surface-bright: '#2c3a4c'
  surface-container-lowest: '#010f1f'
  surface-container-low: '#0d1c2d'
  surface-container: '#122131'
  surface-container-high: '#1c2b3c'
  surface-container-highest: '#273647'
  on-surface: '#d4e4fa'
  on-surface-variant: '#c6c6cd'
  inverse-surface: '#d4e4fa'
  inverse-on-surface: '#233143'
  outline: '#909097'
  outline-variant: '#45464d'
  surface-tint: '#bec6e0'
  primary: '#bec6e0'
  on-primary: '#283044'
  primary-container: '#0f172a'
  on-primary-container: '#798098'
  inverse-primary: '#565e74'
  secondary: '#4cd7f6'
  on-secondary: '#003640'
  secondary-container: '#03b5d3'
  on-secondary-container: '#00424e'
  tertiary: '#d0bcff'
  on-tertiary: '#3c0091'
  tertiary-container: '#1e0052'
  on-tertiary-container: '#9162fc'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#dae2fd'
  primary-fixed-dim: '#bec6e0'
  on-primary-fixed: '#131b2e'
  on-primary-fixed-variant: '#3f465c'
  secondary-fixed: '#acedff'
  secondary-fixed-dim: '#4cd7f6'
  on-secondary-fixed: '#001f26'
  on-secondary-fixed-variant: '#004e5c'
  tertiary-fixed: '#e9ddff'
  tertiary-fixed-dim: '#d0bcff'
  on-tertiary-fixed: '#23005c'
  on-tertiary-fixed-variant: '#5516be'
  background: '#051424'
  on-background: '#d4e4fa'
  surface-variant: '#273647'
typography:
  headline-xl:
    fontFamily: Geist
    fontSize: 40px
    fontWeight: '700'
    lineHeight: 48px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Geist
    fontSize: 32px
    fontWeight: '600'
    lineHeight: 40px
    letterSpacing: -0.01em
  headline-lg-mobile:
    fontFamily: Geist
    fontSize: 28px
    fontWeight: '600'
    lineHeight: 36px
  title-md:
    fontFamily: Geist
    fontSize: 20px
    fontWeight: '500'
    lineHeight: 28px
  body-lg:
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '400'
    lineHeight: 28px
  body-md:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  label-md:
    fontFamily: Geist
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
    letterSpacing: 0.05em
  label-sm:
    fontFamily: Geist
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  base: 8px
  xs: 4px
  sm: 12px
  md: 24px
  lg: 40px
  xl: 64px
  gutter: 16px
  margin-mobile: 20px
  margin-desktop: 48px
---

## Brand & Style
The design system for this platform is built on a "Digital Command Center" narrative. It targets modern educators who require high-performance tools that feel sophisticated rather than academic. The aesthetic is **Ultra-Modern Glassmorphism** mixed with **Futuristic Minimalism**, evoking the feel of a high-end specialized OS.

The UI should feel immersive, calm, and technologically advanced. By utilizing deep space-inspired backgrounds contrasted with vibrant, glowing data points, the design system transforms administrative tasks into a streamlined, cinematic experience.

## Colors
The palette is rooted in a "Deep Space" background to reduce eye strain during long grading sessions. 

- **Primary & Surface:** The Deep Slate Blue (#0F172A) serves as the foundation. The Surface Slate (#1E293B) is used for glassmorphic containers with 60-80% opacity to allow background depth to emerge.
- **Accents:** Electric Cyan and Cosmic Purple are used for interactive states and data visualization. These should often be applied with a 2px-4px "Neon Glow" (outer shadow) to simulate light emission.
- **Status:** Use Neon Green for positive reinforcement (attendance, completion) and Coral Red for urgency (overdue assignments).

## Typography
The system uses a pairing of **Geist** for technical precision in headings and labels, and **Inter** for legible, long-form body text. 

High-contrast white (#FFFFFF) is reserved for primary headings and active states. Soft Grey (#94A3B8) is used for secondary body text to establish clear information hierarchy. For the "Command Center" look, use `label-md` with uppercase styling for section headers and metadata.

## Layout & Spacing
This design system prioritizes a **Mobile-First Fluid Grid**. 

- **Mobile:** A 4-column system with 20px outside margins. 
- **Desktop:** A 12-column centered grid with a max-width of 1440px. 
- **Rhythm:** Use an 8px base unit. Component internal padding should be generous (typically 16px or 24px) to maintain the "Spacious" feel requested. 
- **Reflow:** On mobile, glassmorphic cards stack vertically and span the full width of the margins. On desktop, cards utilize the grid to sit side-by-side to display dashboard metrics.

## Elevation & Depth
Depth is created through **Glassmorphism and Layered Transparency** rather than traditional drop shadows.

1.  **Base Layer:** Solid Deep Slate Blue (#0F172A).
2.  **Surface Layer (Cards/Modals):** Semi-transparent Slate (#1E293B) at 70% opacity with a `20px` background blur. 
3.  **Border Treatment:** Every elevated surface must have a 1px solid stroke. Use a top-down gradient stroke (White at 15% opacity to White at 5% opacity) to simulate a "light catch" on the top edge.
4.  **Neon Accents:** Active elements use an outer glow (`box-shadow: 0 0 15px rgba(6, 182, 212, 0.4)`).

## Shapes
The shape language uses a dual-radius system to create visual interest. 
- **Large Containers/Cards:** Use `rounded-xl` (24px or 1.5rem) to feel friendly and modern.
- **Interactive Elements (Buttons/Inputs):** Use `rounded-md` (8px or 0.5rem) to maintain a precise, "pro-tool" aesthetic.
- **Icons:** Should be enclosed in circular or softly rounded square housings with thin 1.5pt strokes.

## Components
- **Buttons:** Primary buttons use a solid Electric Cyan to Cosmic Purple linear gradient (45deg). Text is Black or Navy for maximum legibility on the bright background.
- **Glass Cards:** Feature a 1px inner border and 24px padding. Content inside should be grouped with subtle separators (1px Slate strokes).
- **Inputs:** Darker than the surface (#0F172A) with a 1px Slate border. On focus, the border glows Electric Cyan.
- **Chips/Status Badges:** Use low-opacity fills (10-15%) of the status color with a solid 1px border of the same color.
- **Navigation:** A bottom-fixed navigation bar on mobile with a heavy background blur and "active" indicators using a small neon dot below the icon.
- **Progress Rings:** High-stroke-weight circular indicators using the accent gradients to show lesson or grading completion.