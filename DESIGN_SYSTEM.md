# SnakeSafe — Design System

> Status: **Draft for review**, companion to `IMPLEMENTATION_PLAN.md` and `ARCHITECTURE.md`.
> Implementation home: `Source-Code/lib/core/theme/app_theme.dart` (tokens) and
> `Source-Code/lib/features/shared/widgets/` (shared components).

---

## 1. Principles

1. **Calm, legible, urgent where it matters.** A frightened user should find the emergency
   action in under a second. Emergency red is reserved for calling for help; everything
   else is calm neutral, blue, or amber.
2. **Never colour alone.** Every status, warning and badge pairs its colour with an icon
   **and** text. Colour is reinforcement, never the message.
3. **No green safety signal around snakes.** The palette has **no green success token at
   all**. No snake, species, identification result, badge or banner may use green, a tick
   mark, a shield-check, a "thumbs up" or any "safe / harmless / OK to touch" indicator.
   "Verified" for a rescuer contact uses **blue** and the words "Authorised rescuer".
4. **Large targets, large type.** Primary actions are at least 56 dp tall; the emergency
   call button is 64 dp. Body text is never below 14 sp; safety-critical guidance is
   18 sp or larger. System text scaling is never capped.
5. **Honest states look honest.** Unknown, unavailable and empty states use neutral amber
   or outline styling with explicit wording — never a success colour and never a blank
   card.

---

## 2. Colour tokens (Material 3, explicit `ColorScheme`)

Do not rely on `ColorScheme.fromSeed` alone for semantic colours; build the scheme from
the seed and then override the semantic roles below so contrast is guaranteed. Widgets
must reference `Theme.of(context).colorScheme` / `context.snakeColors` — no hard-coded
hex values in feature widgets.

### 2.1 Core roles

| Role | Light | Dark | Contrast (pair) |
|---|---|---|---|
| `surface` (app background) | `#FFFBF9` | `#131313` | — |
| `surfaceContainer` (cards) | `#F5F1EE` | `#201F1F` | — |
| `onSurface` | `#1D1B1A` | `#E6E2DF` | 16.68 / 14.43 on `surface` |
| `onSurfaceVariant` | `#49454F` | `#CAC4CF` | 9.09 / 10.89 on `surface` |
| `outline` (borders, dividers) | `#79747E` | `#938F99` | 4.43 / 5.87 on `surface` |
| `primary` | `#0B4F6C` | `#7FD1F0` | — |
| `onPrimary` | `#FFFFFF` | `#003546` | 8.94 / 7.69 on `primary` |
| `primaryContainer` | `#BFE9FF` | `#004D66` | — |
| `onPrimaryContainer` | `#001F2B` | `#BFE9FF` | 13.25 / 7.24 |
| `primary` as text on `surface` | `#0B4F6C` | `#7FD1F0` | 8.69 / 10.87 |

### 2.2 Semantic extension colours (`SnakeSemanticColors` `ThemeExtension`)

| Token | Light | Dark | Used for |
|---|---|---|---|
| `emergency` | `#B3261E` | `#FFB4AB` | Emergency call button, emergency banner |
| `onEmergency` | `#FFFFFF` | `#690005` | Text/icon on emergency |
| `emergencyContainer` | `#FFDAD6` | `#93000A` | Emergency banner background |
| `onEmergencyContainer` | `#410002` | `#FFDAD6` | Text/icon on emergency banner |
| `emergencyText` | `#B3261E` | `#FFB4AB` | Emergency text on `surface` |
| `caution` | `#FFE08A` | `#FFD27A` | Warning/caution containers, demo badge, expired verification |
| `onCaution` | `#3D2E00` | `#3F2A00` | Text/icon on caution |
| `cautionText` | `#6B4E00` | `#FFD27A` | Caution text/icons on `surface` |
| `info` / `verified` | `#0B4F6C` (primary) | `#7FD1F0` | Info, "Authorised rescuer" verified badge |
| `infoContainer` | `#D6EEF8` | `#004D66` | Verified badge / info panel background |
| `onInfoContainer` | `#073B52` | `#BFE9FF` | Text/icon on info container |

Measured contrast (computed from the hex values above, to be locked by a unit test):

| Pair | Ratio | WCAG |
|---|---|---|
| `onEmergency` on `emergency` (button label) | 6.54 light · 7.72 dark | AA ✓ (AAA for large text) |
| `onEmergencyContainer` on `emergencyContainer` (banner) | 13.26 · 7.24 | AAA ✓ |
| `emergencyText` on `surface` | 6.36 · 10.94 | AA ✓ |
| `onCaution` on `caution` | 10.24 · 10.55 | AAA ✓ |
| `cautionText` on `surface` | 7.52 · 13.05 | AAA ✓ |
| `onInfoContainer` on `infoContainer` (derived from primary tokens) | ≥ 7 | AAA ✓ |

**Green is absent from the token set.** A lint-style widget test asserts that no
`Colors.green*`, `Colors.lightGreen*`, `Colors.teal*` or `Color(0xFF..green)` value is
used in `lib/features/` and that no string in the app pairs a snake/result with
"safe", "harmless", "OK to touch" or "go ahead".

### 2.3 Colour usage rules

| Context | Colour | Must also show |
|---|---|---|
| Emergency call button | `emergency` fill | `Icons.call` + "Call emergency services" |
| Emergency/venom safety banner | `emergencyContainer` | `Icons.warning_amber_rounded` + full warning text |
| Snake warning inside species detail / ID result | `emergencyContainer` or `caution` | warning icon + "Never approach, touch or handle any snake" |
| Demo classifier badge | `caution` | `Icons.science_outlined` + "Demo classifier — not a trained model" |
| Authorised, verified rescuer badge | `infoContainer` / `verified` | `Icons.verified_user_outlined` + "Authorised rescuer · verified <date>" |
| Verification expired | `caution` | `Icons.schedule` + "Verification expired — confirm before relying on this contact" |
| Authorisation unknown / unverified | outline + `onSurfaceVariant` | `Icons.help_outline` + "Authorisation unknown / unverified — not shown as authorised" |
| Directory/species/sighting unavailable | `caution` panel | `Icons.cloud_off_outlined` (or `error_outline`) + "… unavailable" + call/first-aid fallback |
| Unknown field ("not recorded", "not chosen") | text `onSurfaceVariant`, italic not required | explicit words, never a dash alone |
| Info / neutral notice | `surfaceContainer` + outline | `Icons.info_outline` + text |
| First-aid steps | neutral cards with numbered badges in `primary` | number + title + body |

Never use `emergency` red for decorative emphasis, destructive-looking ordinary buttons,
or species labels inside the library; reserve it for calling for help and safety warnings.
Even though `primary` is blue, it must never be used as a "safe" indicator on a snake
result either — every snake-related status uses words, icon and the warning/caution styling.

---

## 3. Typography

- **Family:** platform default Material 3 font (Roboto on Android, system UI on web).
  No paid or downloaded fonts, no `google_fonts` dependency.
- **Scale** (from `Typography.material2021` with overrides; sizes in logical pixels):

| Token | Size / line height | Weight | Use |
|---|---|---|---|
| `headlineMedium` | 28 / 36 | 700 | Screen titles ("Snakebite first aid") |
| `headlineSmall` | 24 / 32 | 700 | Section headers, emergency panel heading |
| `titleLarge` | 22 / 30 | 600 | Card titles, button labels for emergency action |
| `titleMedium` | 18 / 26 | 600 | List item titles, first-aid step titles |
| `bodyLarge` | 18 / 28 | 400 | First-aid guidance, safety banner text, key instructions |
| `bodyMedium` | 16 / 24 | 400 | Normal body copy, directory entries |
| `bodySmall` | 14 / 20 | 400 | Captions, source footers, timestamps (never sole carrier of safety info) |
| `labelLarge` | 16 / 20 | 600 | Standard buttons, chips, badges |

- Minimum body size **14 sp**; nothing in guidance or warnings below **16 sp**, primary
  first-aid steps **18 sp**.
- Text scaling: honour `MediaQuery.textScaler` fully (no `maxScaleFactor` clamp). Layouts
  are tested at **200%** scaling with no clipping and no hidden actions.
- Line length on tablets/web capped around 680 dp for readability. Headings wrap, never
  ellipsize safety text. Use sentence case, plain words, no all-caps sentences.

---

## 4. Spacing, shape, elevation, motion

| Token | Value |
|---|---|
| Spacing grid | 4 dp base: 4, 8, 12, 16, 20, 24, 32 |
| Screen horizontal padding | 20 dp (16 dp on narrow devices) |
| Card padding | 16 dp; emergency panel 20 dp |
| Card corner radius | 16 dp |
| Button corner radius | 12 dp (filled/tonal), 12 dp outlined |
| Banner corner radius | 12 dp with 2 dp border in the semantic colour where contrast allows |
| Minimum touch target | 48 × 48 dp everywhere; primary buttons 56 dp; emergency button 64 dp |
| Minimum gap between adjacent tappable controls | 8 dp |
| Elevation | 0–1 for cards; emergency button may use 1. No heavy shadows |
| Motion | 150–250 ms ease; no looping, bouncing or celebratory animation. Respect `MediaQuery.disableAnimations` / reduced-motion (cross-fade or instant). No confetti ever. |

---

## 5. Core components

### 5.1 `EmergencyCallButton` (most important control)

- Full-width `FilledButton.icon`, background `emergency`, foreground `onEmergency`,
  minimum height **64 dp**, radius 12 dp, `titleLarge`-weight label (20 sp, 700).
- Leading `Icons.call` (28 dp). Label: **"Call emergency services"**; on web/unsupported
  callers: "Emergency number: <number>" with the number as selectable text and the same
  visual weight.
- Always first in the reading/focus order on Home and on the ID result screen. Never
  disabled while content loads (the number comes from bundled content; if the number is
  unknown it shows the "Select your region" prompt instead of a disabled red button).
- Semantics: `button`, label includes the number, e.g. "Call emergency services, 112".
- No confirmation dialog, no long-press, no slider.

### 5.2 `SafetyActionBar` (used on identification result)

- Sticky row/column at the **top** of the result view, always visible before any
  candidate card: `EmergencyCallButton` + `OutlinedButton.icon` "Open first aid"
  (56 dp). Candidate cards appear below. Nothing in this bar may be collapsed, scrolled
  away, dismissed or disabled by prediction state.

### 5.3 `SafetyBanner`

- Non-dismissible. `emergencyContainer` background, `onEmergencyContainer` text,
  `Icons.warning_amber_rounded` 28 dp, `bodyLarge` (18 sp).
- Required texts (single source in `SafetyCopy`, versioned with safety content):
  - **Snake warning (photo ID, species detail, sighting):** "Never approach, touch or try
    to catch a snake. Photo identification is a guess, not a safety guarantee — keep a
    safe distance and call a professional."
  - **First-aid intro:** "Call emergency services or get to hospital now. Do not wait
    for identification."
  - **Demo classifier:** amber chip `Icons.science_outlined` + "Demo classifier — not a
    trained model".
- Never uses a check, tick, shield-check or green styling.

### 5.4 Buttons

| Variant | Height | Text | Use |
|---|---|---|---|
| Filled emergency (`emergency`/`onEmergency`) | 64 | 20 sp, 700 | Emergency call only |
| Filled primary (`primary`/`onPrimary`) | 56 | 16–18 sp, 600 | Main positive navigation actions |
| Outlined (`outline` border, `primary` text) | 56 | 16–18 sp, 600 | Secondary actions ("Open first aid" beside call, "Choose region") |
| Text button | ≥ 48 target | 16 sp | Tertiary ("View source", "Retry") |
| Icon button | 48 × 48 | icon 24 | Clear field, info |

Disabled states keep ≥ 3:1 contrast and use a neutral container; **emergency and first-aid
actions are never disabled**.

### 5.5 Cards, lists and badges

- `SpeciesCard` (min height 72): common name `titleMedium`, scientific name italic
  `bodyMedium` (`onSurfaceVariant`), venom-risk chip with icon + text:
  - "Medically significant" → `emergencyContainer` + `Icons.warning_amber_rounded`
  - "Not medically significant — still never approach" → neutral `caution` chip with
    `Icons.info_outline`; no green, no "safe".
  - "Venom risk unknown — treat as venomous" → `caution` + `Icons.help_outline`.
- `DirectoryEntryCard`: name, organisation, service regions, phone as large call action
  (min 56); badge per section 2.3. Missing phone → text "Phone number not recorded",
  no call button. Personal contacts sit under a separate "My contacts" heading with an
  outline person icon and never any authorisation badge.
- `AvailabilityNotice`: icon + title + explanation + optional action. Variants:
  `unavailable`, `empty`, `unknown`, `info`. Uses `caution` for unavailable/empty, outline
  for unknown, info tint for info. Always actionable when safety-relevant ("Call emergency
  services", "Open first aid").
- `SourceFooter`: `bodySmall`, e.g. "First aid content v2026.12-draft · Source: <name> ·
  Reviewed: not yet reviewed". Text only, no badge colour.

### 5.6 Navigation

- Material 3 `NavigationBar`, 5 destinations: Home, Identify, Species, Rescuers, Settings.
  Labels always shown (no icon-only destinations). Selected indicator uses
  `primaryContainer`; icons 24 dp, labels 12–14 sp `labelMedium` with min 48 dp height.
  Home is index 0 and the default. Bottom navigation is never hidden on any screen.

---

## 6. Accessibility requirements (testable)

| ID | Requirement | Check |
|---|---|---|
| DS-A11Y-1 | Text contrast ≥ 4.5:1 (normal) and ≥ 3:1 (large ≥ 24 sp / 18.66 sp bold); icons and control boundaries ≥ 3:1 against their background in both themes. | Contrast unit test on every token pair in section 2 |
| DS-A11Y-2 | Every tappable target ≥ 48 × 48 dp; emergency button 64 dp; primary/secondary buttons 56 dp. | Widget test measuring `getSize` |
| DS-A11Y-3 | 200% text scale causes no overflow, clipping or hidden safety actions on Home, First Aid, ID Result, Rescuers, Species. | Golden/layout tests + manual Chrome check |
| DS-A11Y-4 | Status is conveyed by icon + text, not colour alone. | Widget tests assert icon and text on warning/badge/unavailable widgets |
| DS-A11Y-5 | Emergency call and first aid are first in focus/semantics order on Home and result screens; all controls reachable by keyboard on web with visible focus ring (2 dp `primary` outline, offset 2). | Focus traversal test |
| DS-A11Y-6 | Semantics labels include the number for call buttons and the full warning for banners; decorative icons excluded. | `SemanticsTester` / widget tests |
| DS-A11Y-7 | Reduced motion respected; no animation runs under `disableAnimations`. | Widget test |
| DS-A11Y-8 | No green success colour anywhere; forbidden terms ("safe", "harmless", "OK to touch") absent from UI copy. | Forbidden-token/phrase tests |

---

## 7. Forbidden patterns (design review checklist)

- ❌ Green, tick marks, shield-check, "safe", "harmless", "friendly", "good to move" on
  any snake, species, identification or encounter surface.
- ❌ A green "success" state after a photo prediction.
- ❌ Playful snake mascots, celebratory confetti, gamified scores or badges for encounters.
- ❌ Red used decoratively; red only for emergency call and safety warnings.
- ❌ Dismissible safety banners, snackbar-only warnings, tooltips as the only carrier of
  warnings.
- ❌ Small text (< 14 sp) for warnings, truncated safety copy, hidden emergency actions
  on scroll.
- ❌ Disabled call/first-aid buttons while content loads or when a feature is unavailable.
- ❌ Confirmation dialogs, carousels, long-press or multi-step flows before the dialer.
- ❌ Colour-only status changes (e.g. candidate card tint without the warning banner).

---

## 8. Milestone mapping

| Milestone | Design-system work |
|---|---|
| M1 | `app_theme.dart` with all tokens in section 2, typography overrides, `EmergencyCallButton`, `SafetyBanner`, `SourceFooter`, `AvailabilityNotice`, bottom nav; contrast + green-ban tests |
| M2 | `SpeciesCard`, venom-risk chip variants, species detail warning banner |
| M3 | `DirectoryEntryCard`, authorisation badges (verified/expired/unknown/personal), empty/unavailable notices |
| M4 | Region chip, search field (48 dp, clear button with label), selectable cards |
| M5 | `DemoClassifierBadge`, `SafetyActionBar`, result screen layout ordering test |
| M6 | 200% scale, focus order, reduced motion and reduced-transparency audit across all screens |
