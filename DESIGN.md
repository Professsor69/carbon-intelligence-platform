# Carbon Intelligence Platform — Design System & Frontend Preservation Specification

## 1. Visual Identity & Design Philosophy
The Carbon Intelligence Platform features a distinct, high-fidelity visual identity inspired by editorial financial software. It blends deep forest green anchor surfaces with crisp surgical white/neutral working canvases.

**Core Invariants:**
- **No Redesign**: The existing design system, color palette, typography hierarchy, card elevations, button styling, and layout proportions must be strictly preserved.
- **No Third-Party Component Suites**: Do not introduce Tailwind, Material 3 defaults, Bootstrap, or foreign component libraries.
- **Enterprise Restraint**: No cartoonish 3D graphics, no multi-color neon gradients, no excessive corner radii (>10px), and no ad-hoc inline styling.

---

## 2. Design Tokens & Visual Specs

### 2.1 Color System (`lib/core/theme/colors.dart`)
```dart
// Deep Forest Palette (Anchor Branding & Navigation)
static const Color forest900 = Color(0xFF132A1C); // Darkest shadow / mobile bar
static const Color forest800 = Color(0xFF1B3826); // Primary Deep Forest Green
static const Color forest700 = Color(0xFF234731); // Dark container border
static const Color forest600 = Color(0xFF2E5A3F); // Active nav item / accent
static const Color forestBadge = Color(0xFF76A685); // Sage badge text on dark
static const Color forestBadgeBg = Color(0xFFE4EFE7); // Light sage pill background

// Neutral & Surface Canvas
static const Color surfaceWhite = Color(0xFFFFFFFF); // Surgical card background
static const Color surfaceOffWhite = Color(0xFFF8F9FA); // Application workspace backdrop
static const Color borderLight = Color(0xFFE5E7EB); // 1px subtle divider & card border
static const Color borderSubtle = Color(0xFFD1D5DB); // Form input outline

// Typography Hierarchy
static const Color textPrimary = Color(0xFF111827); // Darkest slate for headlines & KPIs
static const Color textSecondary = Color(0xFF4B5563); // Standard body & table cell text
static const Color textMuted = Color(0xFF6B7280); // Helper labels & captions

// Semantic Accents
static const Color emeraldGreen = Color(0xFF10B981); // Scope 2 & positive reduction badges
static const Color amberWarning = Color(0xFFF59E0B); // Target delay & medium anomaly
static const Color redDanger = Color(0xFFEF4444); // Hotspot alert & critical non-compliance
```

### 2.2 Typography Hierarchy (`lib/core/theme/typography.dart`)
- **Font Family**: Inter (via Google Fonts or local fallback sans-serif).
- **H1 Headline**: 28px, SemiBold (w600), -0.02em letter spacing, `textPrimary`.
- **H2 Section Title**: 20px, SemiBold (w600), -0.01em letter spacing, `textPrimary`.
- **H3 Card Header**: 16px, SemiBold (w600), `textPrimary`.
- **KPI Numeric Display**: 26px–32px, Bold (w700), tabular figures, `textPrimary`.
- **Badge / Pill**: 10.5px–11px, SemiBold (w600), 0.08em letter spacing, uppercase.
- **Body Regular**: 13.5px–14px, Regular (w400), 1.5 line height, `textSecondary`.
- **Caption / Meta**: 11px–12px, Regular (w400), `textMuted`.

### 2.3 Proportions, Spacing & Elevation (`lib/core/theme/spacing.dart`)
- **Spacing Units**: 4pt grid system (`xs: 4`, `sm: 8`, `md: 12`, `lg: 16`, `xl: 24`, `xxl: 32`).
- **Corner Radii**: Standardized strictly at `6px` for small controls, `8px` for inputs/buttons, and `10px` for cards.
- **Card Styling**: `CICard` wrapper: Background `Color(0xFFFFFFFF)`, Border `1px solid Color(0xFFE5E7EB)`, Border Radius `10px`, zero harsh dropshadows.

---

## 3. Component Preservation & Rebuild Strategy

| Component / Module | Existing Status | Action | Implementation Rules |
| :--- | :--- | :--- | :--- |
| **`CIColors`, `CITypography`, `CISpacing`, `CITheme`** | Working | **Preserve** | Maintain all existing color constants, text styles, and theme configurations. |
| **`CIButton`, `CITextField`, `CIToggle`, `CICard`** | Working | **Preserve** | Core shared UI building blocks; keep 100% backward compatible. |
| **`CIAuthLayout`** | Working | **Preserve** | Editorial split-screen desktop & responsive stacked mobile layout. |
| **`LoginPage`** | Working | **Improve** | Preserve branding layout; remove demo access button; enforce real auth. |
| **`EnterpriseSignupPage`** | Working | **Preserve & Improve** | Multi-step enterprise registration; connect to real hierarchy initialization. |
| **`DualAxisCorrelationChart`** | Working (US-02) | **Preserve** | Keep high-performance custom canvas financial-emissions correlation rendering. |
| **`HeatmapGridWidget`** | Working (US-03) | **Preserve & Improve**| Preserve grid layout; wire to live department ledger data; remove mock fallback. |
| **`HotspotDrilldownDialog`** | Working (US-03) | **Preserve** | Keep contributing activities drawer; connect to backend mitigation service. |
| **`PersonalDashboardPage` & Widgets** | Working (US-01) | **Preserve** | Keep personal carbon tracking intact; isolate from enterprise routing. |
| **`sample_dataset_provider.dart`** | Demo Artifact | **Remove** | Completely delete; views must render empty state when no data exists. |
| **Enterprise Navigation Header & Shell** | Incomplete | **Rebuild** | Create persistent enterprise layout with entity/subsidiary switcher and full tab suite. |
| **Data Ingestion Wizard** | Partial (CSV only) | **Rebuild** | Support CSV + Excel (.xlsx) with step-by-step column mapping and live validation preview. |
| **Organization Hierarchy Visualizer** | Missing | **Newly Introduce**| Tree-view / cascading card component displaying Company → Subsidiary → Facility → Department. |
| **BRSR / ISO Report Generator** | Missing | **Newly Introduce**| Report export modal with framework selector (BRSR Core, GHG Protocol, ISO 14064-1) and PDF generation. |

---

## 4. Responsive Layout Rules & Viewport Breakpoints
- **Desktop (>= 1024px)**: Dual-panel layout for auth; fixed 240px enterprise navigation rail; multi-column KPI grids and side-by-side charts.
- **Tablet (768px – 1023px)**: Responsive wrap; KPI cards flow into 2x2 grid; full-width stacked charts.
- **Mobile (< 768px)**:
  - Navigation shifts to top app bar with sliding drawer.
  - Zero horizontal overflow: All flex rows containing labels/values must use `Expanded` or `Wrap` with `runSpacing`.
  - Fix known mobile overflow in score/breakdown cards.
