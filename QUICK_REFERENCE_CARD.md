# Vysera - Quick Reference Card (All-in-One)

> ⚠️ **ARCHIVED (Historical Reference)** — Konten di bawah ini berasal dari fase *Design Audit & Flutter Scaffold* (Oktober 2024) dan sebagian besar path/struktur sudah **tidak lagi berlaku** setelah migrasi ke root `lib/` (lihat `PHASE71_RECOVERY_REPORT.md`). Untuk acuan terkini, gunakan:
> - 📋 [MASTER_ROADMAP.md](MASTER_ROADMAP.md) — Single Source of Truth phase & progres (`v1.4`)
> - 🔄 [EXECUTION_PLAN.md](EXECUTION_PLAN.md) — Single Source of Truth workflow multi-agent (`v2.1`)
> - 🧩 Struktur aktual: `lib/core/`, `lib/features/`, `lib/shared/`, `lib/presentation/`, `test/`

## 📍 File Locations

### Documentation
- ✅ Full Audit Report: `docs/Vysera_Design_System_Audit_Phase5.1.md`
- ✅ Next Steps Checklist: `NEXT_STEPS_CHECKLIST.md`
- ✅ Completion Report: `COMPLETE_FLUTTER_SCAFFOLD_REPORT.md`

### Flutter Project (Current Structure)
- ✅ Project Root: `/d/projects/Vysera` (bukan `vysera_flutter/`)
- ✅ Entry Point: `lib/main.dart` & `lib/app.dart`
- ✅ Theme Config: `lib/core/theme/vysera_theme.dart`
- ✅ Design Tokens: `lib/core/theme/tokens/` (`colors`, `typography`, `spacing`, `border_radius`)
- ✅ Shared Components: `lib/shared/` (bukan `lib/core/components/`)

---

## 🎨 Design Tokens (Canonical Values)

### Colors
```dart
primary = #4F46E5      // Indigo-600
onPrimary = #FFFFFF
background = #FAF8FF   // Cool neutral off-white
surface = #FAF8FF
mutedText = #64748B
border = #E2E8F0
```

### Typography
```dart
Display: 32px / lh 40px / w 400
Headline: 20px / lh 28px / w 600
Body: 16px / lh 24px / w 400
Label: 13px / lh 16px / w 500
```

### Spacing (Unit = 4px)
```dart
md = 16px, lg = 24px, xl = 48px
```

### Border Radius
```dart
xl = 16px, xxl = 24px, full = 9999px
```

---

## 🧩 Component Library (Import Patterns)

```dart
// Buttons
import 'package:vysera/core/components/buttons/buttons.dart';
VyseraPrimaryButton(text: 'Get Started', trailingIcon: Icons.arrow_forward);
VyseraSecondaryButton(text: 'Skip', onTap: () {});

// Inputs
import 'package:vysera/core/components/inputs/inputs.dart';
VyseraSearchBar(placeholder: 'Search everything...');
VyseraPermissionToggleRow(icon: Icons.notifications, title: 'Notifications');

// Layout
import 'package:vysera/core/components/layout/layout.dart';
VyseraTopAppBar(title: 'Today', showBackButton: true);
VyseraBottomNavBar(tabs: [...], selectedIndex: 0, showFloatingActionButton: true);

// Cards
import 'package:vysera/core/components/cards/cards.dart';
VyseraSpaceCard(icon: Icons.work, title: 'Work Space', hasAIIndicator: true);
VyseraKPIMetricCard(icon: Icons.check_circle, value: 12, label: 'Tasks');

// States
import 'package:vysera/core/components/indicators/indicators.dart';
VyseraEmptyState(title: "Your workspace is ready.", icon: Icons.auto_awesome);
VyseraErrorState(title: 'Something went wrong', onRetry: () => refresh());
VyseraSuccessState(onConfirm: () => navigateToToday());
```

---

## 📱 Screen Inventory (Audit Results)

### Core Screens (Keep as Final)
1. ✅ Today Dashboard (`today_premium_refinement.html`)
2. ✅ Spaces List (`spaces_refined_contexts.html`)
3. ✅ User Profile (`profile.html`)
4. ✅ Calendar View (`calendar.html`)
5. ✅ Space Detail (parent template with 6 tabs)
6. ✅ AI Assistant Dashboard (`ai_assistant_dashboard.html`)
7. ✅ Global Search Discovery (`global_search_discovery.html`)
8. ✅ Global Search Results (`global_search_results.html`)

### App Flow Screens (Keep as Final)
1. ✅ Setup Step 1 (Personalization)
2. ✅ Setup Step 2 (AI Configuration)
3. ✅ Setup Step 3 (Permissions)
4. ✅ Empty State
5. ✅ Error State
6. ✅ Loading State
7. ✅ Offline State
8. ✅ Success State

**Total:** 18 canonical screens identified and documented

---

## 🛠️ Tech Stack Decisions Needed

### Select One for Each Category

**State Management:**
- [ ] Riverpod (recommended) - Modern, scalable
- [ ] BLoC/Cubit - Enterprise standard
- [ ] Provider - Simplest

**Routing:**
- [x] GoRouter (pre-selected) - Declarative, deep linking
- [ ] AutoRoute
- [ ] Native Navigator

**Database:**
- [ ] Hive (local-first recommended)
- [ ] SQLite
- [ ] Firebase Firestore

**Authentication:**
- [ ] Self-hosted Vysera accounts
- [ ] Third-party OAuth only
- [ ] Hybrid approach

**Notes Editor:**
- [ ] Basic rich text (MVP first)
- [ ] Full WYSIWYG
- [ ] Block-based editor

---

## 🚀 Getting Started Commands

```bash
# Install Flutter (if not already installed)
flutter --version

# Navigate to project root (current structure)
cd D:/projects/Vysera

# Get dependencies
flutter pub get

# Analyze (quality gate)
flutter analyze

# Run tests
flutter test

# Run development server
flutter run
```

---

## ⏰ Timeline Estimates

| Phase | Duration | Output |
|-------|----------|--------|
| Components Library | 1 week | All reusable widgets |
| Today Screen | 3-4 days | Main dashboard functional |
| Spaces + Profile | 4-5 days | Core navigation complete |
| Setup Wizard | 2 days | Onboarding flow done |
| AI Dashboard | 3-4 days | Quick actions working |
| Calendar | 1 week | Month + Agenda views |
| Notes Editor | 1-2 weeks | Rich text functionality |
| Tasks CRUD | 1 week | Task management |
| Global Search | 3-4 days | Cross-content search |
| Polish & Testing | 1 week | Animations, dark mode |

**Total to MVP:** ~6-8 weeks

---

## 📞 How to Proceed

1. **Review:** Open `docs/Vysera_Design_System_Audit_Phase5.1.md`
2. **Decide:** Confirm tech stack preferences from quick reference card above
3. **Reply:** Send your decisions here in chat
4. **Implement:** I'll generate remaining components based on your choices
5. **Test:** You'll be able to run Flutter app locally with scaffold

---

## 💡 Pro Tips

- Use barrel files for clean imports (`export 'components/buttons/buttons.dart'`)
- Follow token system strictly (no hardcoded values scattered)
- Test components individually before integrating into screens
- Keep M3 guidelines in mind for spacing, elevation, colors
- Document any design deviations from spec in separate notes

---

*Quick Reference v1.0 • October 2024 • Vysera Design System*
