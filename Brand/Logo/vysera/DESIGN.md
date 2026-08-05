---
name: Vysera
colors:
  surface: '#faf8ff'
  surface-dim: '#d2d9f4'
  surface-bright: '#faf8ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f2f3ff'
  surface-container: '#eaedff'
  surface-container-high: '#e2e7ff'
  surface-container-highest: '#dae2fd'
  on-surface: '#131b2e'
  on-surface-variant: '#464555'
  inverse-surface: '#283044'
  inverse-on-surface: '#eef0ff'
  outline: '#777587'
  outline-variant: '#c7c4d8'
  surface-tint: '#4d44e3'
  primary: '#3525cd'
  on-primary: '#ffffff'
  primary-container: '#4f46e5'
  on-primary-container: '#dad7ff'
  inverse-primary: '#c3c0ff'
  secondary: '#505f76'
  on-secondary: '#ffffff'
  secondary-container: '#d0e1fb'
  on-secondary-container: '#54647a'
  tertiary: '#7e3000'
  on-tertiary: '#ffffff'
  tertiary-container: '#a44100'
  on-tertiary-container: '#ffd2be'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#e2dfff'
  primary-fixed-dim: '#c3c0ff'
  on-primary-fixed: '#0f0069'
  on-primary-fixed-variant: '#3323cc'
  secondary-fixed: '#d3e4fe'
  secondary-fixed-dim: '#b7c8e1'
  on-secondary-fixed: '#0b1c30'
  on-secondary-fixed-variant: '#38485d'
  tertiary-fixed: '#ffdbcc'
  tertiary-fixed-dim: '#ffb695'
  on-tertiary-fixed: '#351000'
  on-tertiary-fixed-variant: '#7b2f00'
  background: '#faf8ff'
  on-background: '#131b2e'
  surface-variant: '#dae2fd'
  border: '#E2E8F0'
  muted-text: '#64748B'
typography:
  display:
    fontFamily: Inter
    fontSize: 32px
    fontWeight: '400'
    lineHeight: 40px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Inter
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
  body-md:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  label-sm:
    fontFamily: Inter
    fontSize: 13px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.05em
  display-mobile:
    fontFamily: Inter
    fontSize: 28px
    fontWeight: '400'
    lineHeight: 36px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  unit: 4px
  margin-mobile: 16px
  margin-tablet: 24px
  margin-desktop: 48px
  gutter: 16px
  container-max-width: 1200px
---

## Brand & Style
This design system is built for a "Personal Life Operating System" that prioritizes mental clarity and functional elegance. The brand personality is calm, premium, and highly organized, aiming to reduce cognitive load through an editorial-inspired interface.

The design style is **Minimalist / Modern**, drawing inspiration from Material 3’s structural logic but stripping away depth in favor of a sophisticated, flat aesthetic. It utilizes generous whitespace, high-quality typography, and a "less but better" approach to UI elements. The interface feels intentional and grounded, avoiding trendy visual effects like glassmorphism to ensure long-term utility and a "digital sanctuary" atmosphere.

## Colors
The palette is rooted in a serene, professional spectrum. The **Indigo Primary** acts as the singular point of focus for calls to action and active states. The core of the experience relies on the interaction between the **Slate Background** and **White Surface** areas to create a clear visual hierarchy without the need for shadows.

Text uses a deep Slate (#0F172A) for maximum legibility, while a Muted Slate (#64748B) is reserved for secondary information and metadata. The "Border" color (#E2E8F0) is the primary tool for defining structure and containment.

## Typography
The system uses **Inter** exclusively to maintain a clean, utilitarian, yet modern feel across all platforms. 

- **Display** styles use a light tracking reduction to feel more "editorial."
- **Headlines** utilize semibold weights to provide clear section breaks within long-form content.
- **Labels** are strictly uppercase with increased letter-spacing to distinguish them from body content, ideal for category tags and timestamps.
- Ensure a minimum line-height of 1.5x for body text to maintain the "calm" and airy feel of the system.

## Layout & Spacing
The layout follows a **Fluid Grid** model with high internal padding to prevent information density from feeling overwhelming. 

- **Mobile:** 4-column grid with 16px margins.
- **Tablet:** 8-column grid with 24px margins.
- **Desktop:** 12-column grid with 48px margins and a maximum container width of 1200px to maintain line length readability.

Spacing follows a strict 4px/8px baseline grid. Use 32px or 48px vertical gaps between major content blocks to enforce the editorial aesthetic. Elements should feel like they have "room to breathe."

## Elevation & Depth
This design system intentionally rejects shadows. Depth is conveyed through **Tonal Layering** and **1px Solid Borders**.

- **Level 0 (Background):** #F8FAFC. Used for the main canvas.
- **Level 1 (Surface):** #FFFFFF. Used for cards, containers, and input areas. These are always defined by a 1px border (#E2E8F0) rather than a shadow.
- **Interactions:** When an item is pressed or focused, use a subtle background tint (Indigo at 5-10% opacity) or a 2px border stroke rather than increasing elevation.

## Shapes
The shape language combines Material 3's modern geometry with a flat execution. 

- **Cards & Containers:** Use a consistent 16px (`rounded-lg`) corner radius to soften the interface.
- **Interactive Elements:** Buttons, chips, and pills use a "full" radius (100px) to create a distinct tactile contrast against the rectangular grid of the content.
- **Inputs:** Use the same 16px radius as cards to maintain structural harmony.

## Components
- **Buttons:** Large, pill-shaped (100px radius). Primary buttons use Indigo background with White text. Secondary buttons use a 1px Slate border with Indigo text.
- **Cards:** White surface, 16px radius, 1px #E2E8F0 border. No shadow. Internal padding should be at least 20px.
- **Chips/Tags:** Pill-shaped, small uppercase label. Use a light Slate background (#F1F5F9) for neutral tags and light Indigo (#EEF2FF) for active ones.
- **Input Fields:** 16px radius, 1px border. Focused state increases border thickness to 2px Indigo. Use "Body" typography for input text.
- **Lists:** Clean dividers using 1px #E2E8F0. Provide ample vertical padding (16px+) between list items to maintain the "Personal OS" organizational feel.
- **Navigation:** Bottom navigation for mobile (Android-first) should use the same flat surface rules: a solid white bar with 1px top border and pill-shaped active state indicators.