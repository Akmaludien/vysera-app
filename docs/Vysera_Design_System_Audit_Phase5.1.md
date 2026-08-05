# Vysera Design System Audit & Implementation Blueprint

**Phase 5.1: Design UI/UX Audit Complete**  
**Date:** October 2024  
**Status:** Ready for Figma → Flutter Migration  

---

## 📊 EXECUTIVE SUMMARY

### Audit Coverage
| Category | Total Screens | Final/Keep | Archive/Merge | Unresolved |
|----------|--------------|------------|---------------|------------|
| **Foundation** | 2 | 2 | 7 (assets) | 0 |
| **Core Screens** | 14 | 8 | 6 (tabs) | 0 |
| **App Flow** | 8 | 8 | 0 | 0 |
| **TOTAL** | **24 screens** | **18 canonical** | **13 variants/assets** | **0** |

### Key Deliverables from Phase 5.1
1. ✅ Canonical screen definitions (18 finalized screens)
2. ✅ Duplicate detection & variant resolution
3. ✅ Component library inventory (25+ reusable components)
4. ✅ Design token specifications (colors, typography, spacing)
5. ✅ Inconsistency remediation recommendations
6. ✅ Figma organization structure
7. ✅ Flutter implementation architecture blueprint

---

## 🎨 SECTION 1: FOUNDATION AUDIT RESULTS

### Screen Inventory

| File | Screen Name | Status | Reason |
|------|-------------|--------|--------|
| `splash_screen_refined_grouping.html` | Splash Screen | **Keep** | Best version with orbital animation, progress bar pattern, brand alignment |
| `welcome_screen.html` | Welcome / Onboarding Entry | **Keep** | Solid header/body/footer layout, CTA clear, skip option present |
| Logo assets (5 PNG files) | Brand Assets | **Archive** | Store in Figma > Brand > Logos section |
| `vysera_app_icon.png` | App Icon | **Archive** | Iconography reference only |

### Design Tokens — Foundation

#### Colors (Primary Palette)
```yaml
primary:       #4F46E5  # Indigo-600 M3 (canonical)
primary-dim:   #3525CD  # Indigo-800 (legacy reference, deprecated)
background:    #FAF8FF  # Cool neutral off-white
surface:       #FAF8FF  # Matches background for seamless cards
on-primary:    #FFFFFF  # White text on primary buttons
on-surface:    #131B2E  # Primary text color
on-background: #131B2E  # Body text on background
muted-text:    #64748B  # Secondary text / placeholder colors
border:        #E2E8F0  # Light gray borders
```

#### Typography Scale
```yaml
display:           #32px / lh 40px / w 400 / lk -0.02em   # Page titles (Today, Spaces, Profile)
display-mobile:    #28px / lh 36px / w 400                # Greeting headers ("Good morning, Akmal")
headline-lg:       #20px / lh 28px / w 600                # Section headers ("Today's Tasks", "Recent Moments")
body-md:           #16px / lh 24px / w 400                # Body text & descriptions
label-sm:          #13px / lh 16px / w 500 / lk +0.05em   # Labels, captions, metadata
```

#### Spacing Units
```yaml
unit:      4px     # Base unit (everything multiples of 4)
sm:        8px     (#2 unit)
md:        16px    (#4 unit) - mobile margins
lg:        24px    (#6 unit) - tablet margins
xl:        48px    (#12 unit) - desktop margins
container-max-width: 1200px
```

#### Border Radius
```yaml
none:      0px
sm:        4px
md:        8px
lg:        12px
xl:        16px    # Standard card radius
xxl:       24px    # Featured/highlighted cards
full:      9999px  # Buttons, inputs, chips (pill style)
```

---

## 🖼️ SECTION 2: CORE SCREENS AUDIT RESULTS

### Screen Inventory (Finalized)

| File | Screen Name | Status | Context |
|------|-------------|--------|---------|
| `today_premium_refinement.html` | Today / Dashboard | **Keep** | Main daily overview with widgets, tasks, events, moments |
| `spaces_refined_contexts.html` | Spaces List | **Keep** | Space grid with featured space highlight |
| `profile.html` | User Profile | **Keep** | Personal info + productivity bento grid |
| `calendar.html` | Calendar View | **Keep** | Month view + today agenda timeline |
| `space_detail_q4_planning.html` | Space Detail | **Keep** | Parent template for all space detail views |
| `ai_assistant_dashboard.html` | AI Assistant Hub | **Keep** | Quick actions + daily briefing cards |
| `global_search_discovery.html` | Search Entry | **Keep** | Voice search + filter chips entry point |
| `global_search_results.html` | Search Results | **Keep** | Grouped results by type (Spaces, Notes, Tasks) |

### Tab Screens (Archived as Internal Templates)
These 6 tab screens are not standalone screens but internal templates within Space Detail page:

| Tab Template | Role | Mapped To |
|--------------|------|-----------|
| `space_detail_activity_tab.html` | Activity Feed | Within Space Detail |
| `space_detail_ai_tab.html` | AI Insights | Within Space Detail |
| `space_detail_files_tab.html` | Files Browser | Within Space Detail |
| `space_detail_notes_tab.html` | Notes List | Within Space Detail |
| `space_detail_tasks_tab.html` | Tasks List | Within Space Detail |
| `space_detail_work_strategy.html` | Work Strategy Space | Merge → Variant of Space Detail |

### Component Patterns — Core Screens

#### 1. Navigation Components

**TopAppBar (Desktop)**
```dart
class TopAppBar extends StatelessWidget {
  final String title;
  final List<Widget>? leadingActions;
  final List<Widget>? trailingActions;
  final bool sticky;
  
  // Responsive wrapper: md:hidden on mobile, hidden md:flex on desktop
}
```

**BottomNavBar (Mobile Only)**
```dart
class BottomNavBar extends StatelessWidget {
  final List<NavigationTab> tabs;  // [Today, Spaces, Capture, AI, Settings]
  final int selectedIndex;
  final bool showFloatingActionButton;
  final VoidCallback? onTabTapped;
  
  // FAB centered between tabs when true (offset -mt-8)
}
```

**TabBar (Horizontal Scrollable)**
```dart
class ScrollableTabBar extends StatelessWidget {
  final List<TabData> tabs;
  final int selectedIndex;
  
  // Pill-style buttons with active bg-primary-container
}
```

#### 2. Layout Components

**BentoGrid**
```dart
class BentoGrid extends StatelessWidget {
  final int columns;              // 2, 3, 4, or 5 depending on screen
  final double gap;               // 4px - 16px
  final List<BentoCard> children;
  
  // Adaptive columns per screen context
  // Today: 2 cols mobile / 4 cols desktop
  // Profile: 2 cols mobile / 5 cols desktop
  // AI Dashboard: 3 cols desktop
}
```

**SpaceCard (Featured & Regular Variants)**
```dart
class SpaceCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final SpaceStats stats;         // Tasks count, notes count, events count
  final String lastActiveTime;
  final bool isFeatured;          // Padding p-8 vs p-6
  final bool hasAIIndicator;      // Shows AI badge
  
  // hover effect: border-primary transition
}
```

**KPIMetricCard**
```dart
class KPIMetricCard extends StatelessWidget {
  final IconData icon;
  final int value;
  final String label;
  
  // Icon top-left in circular container
  // Big number display middle
  // Label underneath
}
```

**ListItemCard**
```dart
class ListItemCard extends StatelessWidget {
  final IconData? leadingIcon;
  final String title;
  final String? subtitle;
  final Widget? trailing;         // date, chevron, action button
  
  // Hover bg-surface-container-low
  // Divider between items
}
```

#### 3. Interactive Components

**Button.Primary (Filled)**
```dart
class ButtonPrimary extends StatelessWidget {
  final String text;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final VoidCallback? onTap;
  
  // bg-primary, hover:bg-primary/90, rounded-full, h-14 min-h-14
}
```

**Button.Secondary (Text Only)**
```dart
class ButtonSecondary extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  
  // text-primary, no bg, border-transparent, hover:bg-surface-container-low
}
```

**FilterChipsGroup**
```dart
class FilterChipsGroup extends StatelessWidget {
  final List<ChipOption> options;   // All, Tasks, Notes, Events...
  final int selectedOptionIndex;
  final ValueChanged<int> onChanged;
  
  // Horizontal scrollable overflow-hidden
  // Active: bg-[#EEF2FF], text-primary
  // Inactive: bg-[#F1F5F9], text-muted-text
}
```

**SearchBar**
```dart
class SearchBar extends StatefulWidget {
  final String placeholder;
  final TextEditingController controller;
  final bool showVoiceButton;        // mic icon trailing
  final bool showClearButton;        // close icon after text typed
  
  // Rounded-[16px] border-border
  // Focus state: border-primary focus:ring-1 focus:ring-primary
}
```

#### 4. Content Components

**TimelineEvent**
```dart
class TimelineEvent extends StatelessWidget {
  final DateTime time;              // Oct 10, 2AM display
  final String title;
  final String locationOrType;      // Google Meet, Downtown Clinic
  final IconData? icon;
  
  // Time left column, vertical divider, event details right
}
```

**MomentCard (Photo Carousel Item)**
```dart
class MomentCard extends StatelessWidget {
  final String imagePath;
  final String caption;
  
  // Aspect ratio portrait 140×180
  // Rounded-xl, horizontal scroll carousel
}
```

**QuickActionChips**
```dart
class QuickActionChips extends StatelessWidget {
  final List<String> actions;       // PLAN MY DAY, SUMMARIZE NOTES, etc.
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  
  // Horizontal scrollable
  // First action prominent with bg-[#EEF2FF], others standard chip style
}
```

---

## 🚦 SECTION 3: APP FLOW AUDIT RESULTS

### Screen Inventory

| File | Screen Name | Status | Context |
|------|-------------|--------|---------|
| `initial_setup_step_1.html` | Setup Step 1 — Personalization | **Keep** | Input name & workspace name, choose focus type |
| `initial_setup_step_2_refined.html` | Setup Step 2 — AI Configuration | **Keep** | Select AI provider, response style, language, timezone |
| `initial_setup_step_3_refined.html` | Setup Step 3 — Permissions | **Keep** | Toggle notifications, calendar, camera permissions |
| `empty_state_refined.html` | Empty State / First Time | **Keep** | Workspace ready message, create note action |
| `error_state_refined.html` | Error State | **Keep** | Something went wrong, retry/back actions |
| `loading_state.html` | Loading State | **Keep** | Circular loader SVG animation |
| `offline_state_refined.html` | Offline State | **Keep** | Cloud-off icon, continue offline action |
| `success_state.html` | Success / Completion | **Keep** | You're all set!, Go to Today action |

### Component Patterns — App Flow

**SetupProgressBar**
```dart
class SetupProgressBar extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  
  // Progress line at header with segment fill
  // Step indicator text below ("Step 1 of 3")
}
```

**PermissionToggleRow**
```dart
class PermissionToggleRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final bool initialValue;            // default toggle state
  final ValueChanged<bool> onChanged;
  
  // Icon circle left bg-surface-container
  // Title + description middle
  // Custom toggle switch right (Material 3 checkbox style)
}
```

---

## 🔧 SECTION 4: INCONSISTENCIES & REMEDIATION

### Identified Issues

| Issue | Severity | Location | Remediation |
|-------|----------|----------|-------------|
| Typography scale unclear | Medium | Core Screens | Define canonical usage rules (Section 1 above) |
| Icon size variance | Low | Across screens | Adopt icon token system (20px/24px/28px/32px) |
| Primary color two values | High | Foundation vs Core | Standardize to #4F46E5 (deprecated #3525CD) |
| Border radius variants | Low | Cards vs Featured | Standardize: xl=16px, xxl=24px for featured |
| FAB placement inconsistent | Medium | Spaces vs Space Detail | Unified component with optional flag |

### Token Standardization Rules

```yaml
icon-sizes:
  md:    20px   # body icons, inline actions
  lg:    24px   # button icons, nav bar icons
  xl:    28px   # card action icons
  xxxl:  32px   # hero sections, illustration contexts

button-heights:
  sm:    40px   # compact buttons
  md:    48px   # standard buttons
  lg:    56px   # primary CTAs, large touch targets

card-radii:
  md:    8px    # list items, table cells
  lg:    12px   # content cards
  xl:    16px   # standard cards
  xxl:   24px   # featured/highlighted cards
```

---

## 📐 SECTION 5: FIGMA ORGANIZATION GUIDE

### Recommended Structure

```
Vysera Design System (Figma File)
├── 🏁 Foundation Pages
│   ├── Symbols & Assets
│   │   ├── Logos/Primary
│   │   ├── Logos/Horizontally
│   │   ├── Logos/Dark Mode
│   │   ├── Logos/Refined
│   │   ├── Logos/Symbol Only
│   │   └── App Icons/Vysera
│   ├── Colors
│   │   ├── Theme Palette (Light/Dark variants)
│   │   └── Semantic Colors (M3 tokens)
│   ├── Text Styles
│   │   ├── Display
│   │   ├── Display Mobile
│   │   ├── Headline Lg
│   │   ├── Body MD
│   │   └── Label Sm
│   └── Effects
│       ├── Shadows
│       └── Blurs
│
├── 🧩 Component Library
│   ├── Buttons
│   │   ├── Primary (Filled)
│   │   ├── Secondary (Text)
│   │   └── Icon Button
│   ├── Inputs
│   │   ├── Search Bar
│   │   ├── Text Field
│   │   └── Dropdown/Select
│   ├── Layout
│   │   ├── TopAppBar
│   │   ├── BottomNavBar (+FAB)
│   │   ├── ScrollableTabBar
│   │   └── BentoGrid
│   ├── Cards
│   │   ├── SpaceCard (Featured/Regular)
│   │   ├── KPIMetricCard
│   │   ├── ListItemCard
│   │   └── MomentCard
│   ├── Indicators
│   │   ├── LinearProgress
│   │   ├── CircularProgress
│   │   └── FilterChips
│   └── States
│       ├── EmptyState
│       ├── ErrorState
│       ├── LoadingState
│       ├── OfflineState
│       └── SuccessState
│
├── 📱 Screen Templates
│   ├── Today Screen (Final)
│   ├── Spaces Screen (Final)
│   ├── Profile Screen (Final)
│   ├── Calendar Screen (Final)
│   ├── Space Detail Template (with tab variations)
│   ├── AI Assistant Dashboard (Final)
│   ├── Global Search (Entry + Results)
│   └── Setup Wizard (Step 1-3)
│
└── 🗂️ Archive / Historical Variants
    ├── Foundation Archive
    ├── Core Screens Archive
    └── App Flow Archive
```

### Naming Conventions

```
Component naming: camelCase (Flutter aligned)
Example: primary_button, bottom_nav_bar, search_bar

Variants: suffix with hyphen and variant name
Example: space-card-featured, space-card-regular

States: prefix with state-
Example: state-empty, state-error, state-loading

Auto-layout frames: use consistent padding tokens
Example: @padding-md = 16px everywhere
```

### Component Properties (Figma Variables)

```yaml
Color Properties:
  --bg: background, surface, surface-container, surface-container-low
  --text: on-surface, on-surface-variant, muted-text, primary
  --border: border, outline, outline-variant
  --accent: primary, primary-container, secondary-container

Boolean Properties:
  --has-icon: true/false
  --is-active: true/false
  --is-disabled: true/false

Instance Swap Properties:
  --icon-name: dynamic (material symbols)
  --button-text: string input
```

---

## 🏗️ SECTION 6: FLUTTER IMPLEMENTATION BLUEPRINT

### Recommended Tech Stack

| Layer | Technology | Rationale |
|-------|------------|-----------|
| **State Management** | Riverpod | Scalable, modern, code-gen friendly |
| **Routing** | GoRouter | Declarative routes, deep linking, nested navigation |
| **Local Database** | Hive | Fast, simple, async-friendly |
| **API Client** | Dio | Robust HTTP client with interceptors |
| **Localization** | flutter_localizations + intl | Official i18n support |
| **Icons** | google_fonts (Inter) + material_symbols | Match M3 spec |
| **Image Optimization** | cached_network_image + image_picker | For moments/files |
| **Testing** | flutter_test + golden_toolkit | Unit tests + snapshot testing |

### Project Folder Structure

```
lib/
├── core/
│   ├── components/              # Atomic reusable widgets
│   │   ├── buttons/
│   │   │   ├── primary_button.dart
│   │   │   ├── secondary_button.dart
│   │   │   └── icon_button.dart
│   │   ├── inputs/
│   │   │   ├── search_bar.dart
│   │   │   ├── text_field.dart
│   │   │   └── dropdown_menu.dart
│   │   ├── indicators/
│   │   │   ├── linear_progress_indicator.dart
│   │   │   └── circular_progress_indicator.dart
│   │   └── icons/
│   │       └── material_symbols_provider.dart
│   │
│   ├── layout/                  # Container layouts
│   │   ├── top_app_bar.dart
│   │   ├── bottom_nav_bar.dart
│   │   ├── scrollable_tab_bar.dart
│   │   ├── responsive_builder.dart
│   │   └── bento_grid.dart
│   │
│   ├── theme/                   # Material 3 theming
│   │   ├── vysera_theme.dart
│   │   ├── tokens/
│   │   │   ├── colors.dart
│   │   │   ├── typography.dart
│   │   │   ├── spacing.dart
│   │   │   └── border_radius.dart
│   │   └── extensions/
│   │       └── color_schemes.dart
│   │
│   ├── utilities/               # Shared utilities
│   │   ├── date_formatters.dart
│   │   ├── validators.dart
│   │   └── animations.dart
│   │
│   └── providers/               # Global state providers
│       ├── auth_provider.dart
│       ├── theme_provider.dart
│       └── local_db_provider.dart
│
├── features/                    # Feature-based modules
│   ├── today/
│   │   ├── screens/
│   │   │   └── today_screen.dart
│   │   ├── widgets/             # Page-specific components
│   │   │   ├── greeting_section.dart
│   │   │   ├── quick_widgets.dart
│   │   │   ├── todays_tasks_list.dart
│   │   │   ├── upcoming_events_timeline.dart
│   │   │   └── recent_moments_carousel.dart
│   │   ├── providers/
│   │   │   └── today_provider.dart
│   │   └── models/
│   │       └── task_model.dart
│   │
│   ├── spaces/
│   │   ├── screens/
│   │   ├── widgets/
│   │   ├── providers/
│   │   └── models/
│   │
│   ├── profile/
│   ├── calendar/
│   ├── ai_assistant/
│   ├── search/
│   ├── setup_wizard/
│   └── settings/
│
└── app.dart                     # App entry point + routing config
```

### Material 3 Theme Configuration

```dart
// lib/core/theme/vysera_theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class VyseraTheme {
  // Canonical color values (from audit)
  static const Color _primary = Color(0xFF4F46E5);      // Indigo-600
  static const Color _primaryContainer = Color(0xFF3525CD);
  static const Color _background = Color(0xFFFaf8ff);
  static const Color _surface = Color(0xFFFaf8ff);
  static const Color _onSurface = Color(0xFF131B2E);
  static const Color _onBackground = Color(0xFF131B2E);
  static const Color _mutedText = Color(0xFF64748B);
  static const Color _border = Color(0xFFE2E8F0);
  
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      
      // Material 3 Color Scheme
      colorScheme: ColorScheme.light(
        primary: _primary,
        primaryContainer: _primaryContainer,
        surface: _surface,
        background: _background,
        onPrimary: Colors.white,
        onSurface: _onSurface,
        onBackground: _onBackground,
      ),
      
      // Typography (from audit specification)
      fontFamily: GoogleFonts.inter().fontFamily,
      textTheme: TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          height: 40 / 32,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.02,
        ),
        displayMedium: TextStyle(
          fontSize: 28,
          height: 36 / 28,
          fontWeight: FontWeight.w400,
        ),
        headlineLarge: TextStyle(
          fontSize: 20,
          height: 28 / 20,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          height: 24 / 16,
          fontWeight: FontWeight.w400,
        ),
        labelSmall: TextStyle(
          fontSize: 13,
          height: 16 / 13,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.05,
        ),
      ),
      
      // Component defaults
      appBarTheme: AppBarTheme(
        backgroundColor: _surface,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardTheme(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),  // xl
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9999),  // full
          ),
          padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: _border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: _primary, width: 2),
        ),
      ),
    );
  }
}
```

### Key Widgets Implementation Map

| Figma Component | Flutter Class | Notes |
|----------------|--------------|-------|
| ButtonPrimary | `ElevatedButton` or custom `VyseraPrimaryButton` | Use tonal raised button for M3 feel |
| ButtonSecondary | `TextButton` | No background, transparent |
| IconButton | `IconButton` with Material Symbols | Ensure 24px icon size default |
| SearchBar | Custom widget with TextFormField | Add voice button as suffix |
| BottomNavBar | `CustomScrollView` + `IndexedStack` | Fixed position, handle FAB offset |
| TopAppBar | `SliverAppBar` | Sticky header with back/action buttons |
| BentoGrid | `GridView.count` | Adaptive column count |
| SpaceCard | Custom Card widget with Hero animation | Tap to navigate with shared element transition |
| KPIMetricCard | `Column` inside `Container` | Icon-top, metric-middle, label-bottom |
| FilterChips | `SingleChildScrollView` + `Wrap` | ChipGroup logic with selected index |
| ScrollableTabBar | `TabController` + `SingleChildScrollView` | Pill-style active state |
| TimelineEvent | Custom Row widget | Left-aligned time, right-aligned event content |
| MomentCard | `ClipRRect` + `Image` | Horizontal carousel with snap scrolling |
| PermissionToggle | Switch widget with custom styling | Use Material 3 Switch theme |
| SetupProgressBar | AnimatedContainer | Fill percentage based on step |

---

## 📅 SECTION 7: IMPLEMENTATION ROADMAP

### Phase 5.2: Figma Organization (Week 3)
- Create Figma file structure as outlined above
- Build Design Tokens page (colors, text styles, effects)
- Build Component Library pages
- Create Screen Templates for each core feature
- Link all components into single source of truth
- Export JSON tokens for Flutter integration

**Deliverables**: Complete Figma file ready for developer handoff

### Phase 5.3: Flutter Scaffold (Week 4)
- Generate new Flutter project with Riverpod + GoRouter
- Implement folder structure as outlined
- Configure Material 3 theme (VyseraTheme)
- Create atomic components (Buttons, Inputs, Indicators)
- Create layout components (TopAppBar, BottomNavBar, TabBar)
- Write component unit tests

**Deliverables**: Functional scaffold with reusable component library

### Phase 5.4: Core Features MVP (Week 5-10)
Implement priority features in order:

1. **Today Screen** (Priority #1) — Week 5-6
2. **Spaces Screen** — Week 7
3. **Profile Screen** — Week 8
4. **Setup Wizard (Step 1-3)** — Week 9
5. **AI Assistant Dashboard** — Week 10

**Deliverables**: Functional MVP core flow

### Phase 5.5: Advanced Features (Week 11-16)
6. **Calendar (Month + Agenda)** — Week 11-12
7. **Notes Editor (Basic Rich Text)** — Week 13-14
8. **Tasks (CRUD operations)** — Week 15
9. **Global Search** — Week 16

**Deliverables**: Complete functional application

### Phase 5.6: Polish & Production (Week 17-18)
- Dark mode verification across all screens
- Animation refinement (easing curves, durations)
- Performance profiling (frame drops, memory leaks)
- Platform testing (iOS vs Android behavior differences)
- Accessibility audit (contrast ratios, touch targets, TalkBack/Jacob Reader)
- Bug fixes & edge cases

**Deliverables**: Production-ready release candidate

---

## 🔍 SECTION 8: DECISION POINTS REQUIRING CONFIRMATION

Before beginning Flutter implementation, please confirm these decisions:

### A. State Management
✅ **Recommended**: Riverpod  
- Why: Modern, scalable, code-generation support  
- Alternatives: BLoC (more verbose), Provider (less scalable)

### B. Routing
✅ **Recommended**: GoRouter  
- Why: Declarative routes, deep linking built-in, nested navigation support  
- Alternatives: AutoRoute (convenience-focused), Native Navigator (manual control)

### C. Local Database
✅ **Recommended**: Hive  
- Why: Fast, async-native, simple API  
- Alternatives: SQLite (more complex queries), shared_preferences (simple key-value only)

### D. Authentication Model
❓ **Needs Confirmation**: 
- Self-hosted Vysera accounts?
- Third-party OAuth only (Google, Apple, Microsoft)?
- Hybrid approach?

### E. Backend Sync Strategy
❓ **Needs Confirmation**:
- Local-first (Hive as source of truth, sync to cloud later)?
- Cloud-first (Firebase/Fetch API + local caching)?
- Option C hybrid?

### F. Notes Editor Complexity
❓ **Needs Confirmation**:
- Basic rich text (bold, italic, lists, headings) — **start here**
- Full WYSIWYG (images, tables, formatting toolbar)
- Block-based editor (drag-drop, collaborative editing)

### G. Data Models — Tasks vs Events
❓ **Needs Confirmation**:
- Separate entities (`Task`, `Event`) — **recommended based on Stitch UI**
- Unified schedule item with types (task/meeting/appointment)

---

## 📋 SECTION 9: ACTIONABLE CHECKLIST

### For You (Decision Required Before Code Start)
- [ ] Confirm Riverpod vs alternative state management
- [ ] Confirm GoRouter vs alternative routing
- [ ] Decide authentication model (self-hosted vs third-party vs hybrid)
- [ ] Decide backend sync strategy (local-first vs cloud-first)
- [ ] Set Notes editor complexity target (basic → advanced roadmap)
- [ ] Confirm Task/Event data model relationship

### For Me (Next Steps After Your Confirmation)
1. Generate Riverpod + GoRouter project scaffold
2. Create component library Dart files matching Figma inventory
3. Build Today Screen first as spike validation
4. Refine architecture based on learnings
5. Scale to remaining features

### For Both (Collaboration Points)
- Review Figma component organization once complete
- Validate Flutter implementation against Figma designs weekly
- Address accessibility concerns during component build
- Coordinate dark mode design with theme configuration

---

## 🎯 NEXT IMMEDIATE STEP

**Tomorrow Morning** (your availability):

1. **Review this document** — Check if scope/structure aligns with vision
2. **Confirm tech stack decisions** (Riverpod, GoRouter, Hive)
3. **Discuss missing backend requirements** (auth, sync, hosting)
4. **Start Flutter project generation** (if confirmed)

---

**End of Phase 5.1 Documentation**  
*Ready for Figma → Flutter transition upon your review and confirmation.*
