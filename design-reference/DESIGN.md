---
name: Cyber Rank Protocol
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
  on-surface-variant: '#c3c5d9'
  inverse-surface: '#d4e4fa'
  inverse-on-surface: '#233143'
  outline: '#8d90a2'
  outline-variant: '#434656'
  surface-tint: '#b6c4ff'
  primary: '#b6c4ff'
  on-primary: '#002780'
  primary-container: '#0055ff'
  on-primary-container: '#e3e6ff'
  inverse-primary: '#004dea'
  secondary: '#bdf4ff'
  on-secondary: '#00363d'
  secondary-container: '#00e3fd'
  on-secondary-container: '#00616d'
  tertiary: '#c8c6c5'
  on-tertiary: '#313030'
  tertiary-container: '#686767'
  on-tertiary-container: '#eae6e6'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#dce1ff'
  primary-fixed-dim: '#b6c4ff'
  on-primary-fixed: '#001551'
  on-primary-fixed-variant: '#0039b3'
  secondary-fixed: '#9cf0ff'
  secondary-fixed-dim: '#00daf3'
  on-secondary-fixed: '#001f24'
  on-secondary-fixed-variant: '#004f58'
  tertiary-fixed: '#e5e2e1'
  tertiary-fixed-dim: '#c8c6c5'
  on-tertiary-fixed: '#1c1b1b'
  on-tertiary-fixed-variant: '#474646'
  background: '#051424'
  on-background: '#d4e4fa'
  surface-variant: '#273647'
typography:
  display-lg:
    fontFamily: Inter
    fontSize: 48px
    fontWeight: '800'
    lineHeight: 56px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Inter
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
    letterSpacing: -0.01em
  headline-lg-mobile:
    fontFamily: Inter
    fontSize: 24px
    fontWeight: '700'
    lineHeight: 32px
  headline-md:
    fontFamily: Inter
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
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
  label-caps:
    fontFamily: JetBrains Mono
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.1em
  stat-lg:
    fontFamily: Inter
    fontSize: 20px
    fontWeight: '700'
    lineHeight: 24px
rounded:
  sm: 0.125rem
  DEFAULT: 0.25rem
  md: 0.375rem
  lg: 0.5rem
  xl: 0.75rem
  full: 9999px
spacing:
  container-max: 1280px
  gutter: 24px
  margin-mobile: 16px
  margin-desktop: 48px
  section-gap: 80px
  stack-sm: 8px
  stack-md: 16px
---

## Brand & Style

The design system is engineered to project **High Authority**, **Objective Intelligence**, and **Technical Sophistication**. It caters to C-suite executives and IT security professionals who require rapid, data-backed insights into cybersecurity vendors. 

The aesthetic is **Modern Enterprise with a Dark Narrative**. It balances the dense information requirements of a ranking portal with the premium, sleek finish of high-end cybersecurity marketing.

### Design Principles
- **Precision:** Every pixel serves the data. Grid alignment is absolute.
- **Editorial Credibility:** Use of high-contrast typography and structured "Independent Review" badges to distance the product from sponsored content.
- **Atmospheric Depth:** A dark environment using layered charcoal and deep teals to reduce eye strain during long periods of technical comparison while maintaining a "command center" feel.

## Colors

The palette is rooted in the "Cyber-Command" aesthetic, utilizing high-contrast accents against a deep, monochromatic base.

- **Backgrounds:** The primary surface is `#121212`. Secondary containers use a slightly lighter charcoal to indicate elevation and grouping.
- **Primary (Tech Blue):** Reserved for primary actions, brand indicators, and high-level category navigation.
- **Secondary (Accent Teal):** Used for "Success" states, trust indicators, verification badges, and data visualization highlights.
- **Neutrals:** Text ranges from pure white (`#FFFFFF`) for headlines to Neutral Gray (`#94A3B8`) for secondary metadata and descriptions to maintain clear hierarchy.
- **Utility:** Red is used exclusively for "Critical Threats" or "Vulnerabilities" in company stats; Amber for "Caution."

## Typography

This design system uses **Inter** for its maximum legibility and neutral, professional tone. To lean into the "Tech/Independent Review" aspect, **JetBrains Mono** is introduced for small labels, metadata, and technical specifications, providing a structural, "coded" feel.

- **Hierarchy:** Headlines use heavy weights (700-800) and tight letter spacing for an impactful, authoritative look.
- **Data Display:** For company stats and ranking numbers, use high-contrast white text against the dark background.
- **Metadata:** Use JetBrains Mono for "Last Updated" timestamps and "Trust Score" labels to differentiate them from editorial content.

## Layout & Spacing

The layout follows a **Rigid Grid System** to facilitate comparisons. It uses a 12-column grid for desktop and a single column for mobile.

- **The Comparison Row:** A specific layout pattern for ranking lists where content is distributed horizontally: [Rank #] [Company Logo/Name] [Visual Score Metric] [Key Strength] [CTA].
- **Spacing Rhythm:** Use a strict 8px base unit. Gaps between related data points should be 8px or 16px, while sections are separated by 80px to provide visual "breathing room" in a data-heavy environment.
- **Responsive Behavior:** On mobile, comparison tables reflow into "Score Cards," where the metric is pinned to the top right of the card.

## Elevation & Depth

Hierarchy is established through **Tonal Layering** rather than traditional shadows.

- **Base Level (L0):** `#121212` — Site background.
- **Surface Level (L1):** `#1E1E1E` — Main content cards and list items.
- **Overlay Level (L2):** `#2A2A2A` — Tooltips, dropdowns, and active states.
- **Glassmorphism:** Navigation bars and "Sticky Comparison Trays" use a subtle backdrop blur (20px) with 70% opacity to maintain context of the scroll position while ensuring text readability.
- **Borders:** Use 1px solid borders (`#333333`) for defining data cells. Active or "Top Ranked" items receive a 1px Accent Teal border.

## Shapes

The shape language is **Technical and Crisp**. 

- **Components:** Standard radius is 4px (Soft). This provides a hint of modern refinement while maintaining a serious, industrial aesthetic.
- **Trust Badges:** Circular or hex-shaped containers to signify "Verified" status. 
- **Buttons:** Rectangular with minimal rounding (4px) to reinforce the authoritative, no-nonsense brand persona.

## Components

### Buttons
- **Primary:** Tech Blue (`#0055FF`) background, white text. Sharp 4px corners. High-contrast hover state (brightening the blue).
- **Secondary/Ghost:** 1px Neutral Gray border. Used for "Read Full Review."

### Trust Badges
- **Independent Review Badge:** A stylized seal using Accent Teal. Includes a checkmark icon and "Verified 2024" text in JetBrains Mono.
- **Ranking Indicator:** A large, bold number (Inter 800) with a vertical Teal accent bar to the left.

### Input Fields & Data Filters
- Dark fills (`#0B0B0B`) with subtle 1px borders. Focus states use a glowing Teal inner-shadow to indicate technical activity.

### Comparison Cards
- These are the heart of the system. Each card features a "Quick Stats" sidebar using JetBrains Mono for technical specs (e.g., *Encryption: AES-256*, *Lat: 12ms*).

### Charts & Graphs
- Use Accent Teal for positive trends and Tech Blue for baseline data. Avoid overly rounded "bubble" charts; prefer linear, precise line graphs and bar charts with flat ends.