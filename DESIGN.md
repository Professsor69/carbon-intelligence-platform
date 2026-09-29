# Carbon Intelligence Platform — Design System Specification

## 1. Visual Philosophy & Enterprise Aesthetic
Derived strictly from the primary reference image:
- **Tone**: Financial-grade enterprise SaaS, restrained, authoritative, minimalist, trustworthy.
- **Atmosphere**: Deep forest green editorial anchor balanced against surgical white/off-white clarity.
- **Anti-patterns to avoid**: No cartoonish 3D icons, no noisy saturated gradients, no floating glassmorphism, no oversized rounded pills (>8px radius), and no generic bootstrap cards.

## 2. Color Palette

```
/* Deep Forest Anchor (Left branding panel) */
--color-forest-900: #132A1C (Deepest forest shadow)
--color-forest-800: #1B3826 (Primary deep forest background from reference)
--color-forest-700: #234731 (Subtle border / grid line tone)
--color-forest-600: #2E5A3F (Accent forest)

/* Forest Light Accents (Text & Badges on green) */
--color-forest-badge: #76A685 (Soft sage for "ENTERPRISE SUITE" badge)
--color-forest-text-light: #E4EFE7 (High-contrast subtitle text)
--color-forest-text-dim: #8FA996 (Low-contrast credibility and copyright text)

/* Right Panel Neutrals */
--color-surface-white: #FFFFFF (Form canvas)
--color-surface-subtle: #F9FAFB (Input fill or secondary backdrop)
--color-border-subtle: #E5E7EB (Input borders, dividers)
--color-border-focus: #1B3826 (Focus ring / active input)

/* Typography Grays */
--color-text-primary: #111827 (Headlines, "Welcome back", active labels)
--color-text-secondary: #6B7280 (Subtitles, helper text, inactive labels)
--color-text-muted: #9CA3AF (Placeholders, secondary icons)

/* Interactive Accents */
--color-btn-primary: #1B3826 (Deep forest green button)
--color-btn-primary-hover: #142B1D
--color-btn-secondary-border: #D1D5DB (Google / Outline buttons)
--color-accent-link: #1B3826 (Dark green underline links)
--color-error: #DC2626
--color-success: #16A34A
```

## 3. Typography System
- **Font Family**: Inter, SF Pro, or system sans-serif.
- **Headings**:
  - H1 ("Welcome back"): 28px / SemiBold (600) / Tracking: -0.02em / Color: `#111827`.
  - Brand Heading ("Carbon Intelligence"): 26px / SemiBold (600) / Tracking: -0.01em / Color: `#FFFFFF`.
- **Badges**:
  - "ENTERPRISE SUITE": 11px / Medium (500) / Letter Spacing: 0.12em / Uppercase / Color: `#76A685`.
- **Body & Labels**:
  - Input Labels: 13px / Medium (500) / Color: `#374151`.
  - Input Text / Placeholders: 14px / Regular (400) / Color: `#111827` / `#9CA3AF`.
  - Body Description: 15px / Regular (400) / Line-height: 1.55 / Color: `#E4EFE7`.
  - Secondary Links / Checkbox: 13px / Regular or Medium / Color: `#4B5563` & `#1B3826`.
  - Footer Disclaimers: 11px / Regular (400) / Line-height: 1.4 / Color: `#8FA996`.

## 4. Proportions & Spacing
- **Desktop Split**: 55% Left (Brand green panel) / 45% Right (Authentication form).
- **Corner Radii**:
  - Inputs: 6px - 8px.
  - Primary / Secondary Buttons: 6px - 8px.
  - Brand Logo Icon Badge: 10px.
- **Input Dimensions**: Height: 44px, Horizontal Padding: 14px.
- **Button Dimensions**: Height: 46px, Horizontal Padding: 16px.

## 5. Responsive Behavior
- **Desktop (>= 1024px)**: Full dual-panel layout. Left 55% displays branding, subtle horizontal grid lines, and credibility footer. Right 45% centers the auth container (max width ~420px).
- **Tablet (768px - 1023px)**: Proportions adjust to 45% / 55% or a compact side rail.
- **Mobile (< 768px)**: Left panel condenses into a sleek deep green top header with the logo, enterprise badge, and tagline. Form sits cleanly below on white background with zero horizontal scrolling.

## 6. Personal Dashboard Design System (Figma Spec)
Derived directly from the Carbon Intelligence Figma design system:
- **Canvas**: Clean soft gray background (`#F9FAFB`) with surgical card elevation (`#FFFFFF`, 1px border `#E5E7EB`, 10px radius).
- **Top Navigation Bar**:
  - Sticky header (`#FFFFFF`) with brand logo icon (forest green leaf with emerald spark), "Personal Edition" pill badge, user avatar, and quick "Log Activity" button.
- **KPI Summary Cards**:
  - 4 metrics: "Today's Footprint" (primary highlight with circular icon badge), "7-Day Average", "Month to Date", "Target Delta".
  - Clean numeric typography (28px bold with small sub-unit `kg CO₂e`).
- **Interactive Historical Chart**:
  - Line & area gradient curve with `#1B3826` stroke and subtle green fill.
  - Interactive hover vertical cursor with tooltips rendering exact date + emissions value.
  - Range toggle pill (`7D` vs `30D`) in card header.
- **Category Breakdown Widget**:
  - Proportional segmented progress bar with semantic tokens:
    - Transportation: Forest Green (`#1B3826`)
    - Electricity: Emerald (`#10B981`)
    - Future categories: Amber (`#F59E0B`), Slate (`#64748B`)
  - Detailed legend listing kg CO₂e and exact % contribution.
- **Activity Ledger**:
  - Clean tabular rows with activity category icon, specific vehicle/utility badge, date, amount with unit, authoritative calculated kg CO₂e, and row action buttons (Edit, Delete).
- **Add / Edit Activity Dialog**:
  - Responsive dialog (max width 520px) with segmented category switch (Transportation vs. Electricity).
  - Mode selector chips (Car, Motorcycle, Bus, Train, Metro, Bicycle, Walking).
  - Dynamic real-time calculated estimate preview before committing to backend.
