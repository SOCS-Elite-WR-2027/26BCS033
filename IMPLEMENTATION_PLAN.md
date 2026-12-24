# SnakeSafe — Implementation Plan

> Status: **Draft for approval** (Step 2). No app code has been written yet.
> Repository root for this plan and all git commands: `Common-Template/`.
> Flutter project root: `Common-Template/Source-Code/`.

---

## 1. Goal

**App name:** SnakeSafe

**Statement:** A safety-first Flutter app for people who encounter a snake. It gives
offline snakebite first aid and one-tap emergency calling first, a regional species
reference library and directory of authorised rescuers second, and optional photo-based
identification as advisory information only.

**Outcome (what "done" looks like):** Open the app with no network and no permissions
granted and the home screen already shows *Call emergency services* and *Snakebite first
aid*. Pick a region by name, browse species reported there and authorised rescuers for
that region, and try a photo. The photo result is explicitly labelled a demo guess and
shows the safety notice, emergency call and first aid actions before any candidate name.
Nothing in the app ever tells the user a snake is safe to approach, and no safety action
depends on a photo or a prediction.

**Hard constraints (from the agreed problem statement):** INV-1 to INV-7 and acceptance
criteria AC-FA, AC-ID, AC-RC, AC-OP, AC-VR. If a feature cannot meet them it does not
ship.

---

## 2. Working features vs demo features

### Working features (real, functional, tested)

| # | Feature | What actually works | Honest limit |
|---|---|---|---|
| W1 | **Offline emergency guidance** | Bundled, versioned first-aid JSON rendered on-device; home + first-aid screen work with no network, no permissions, no login. | Content is a cited starter draft pending named-protocol review (open question Q2). |
| W2 | **Emergency call action** | `tel:` dialer launch via `url_launcher` on supported platforms; on web/desktop the configured number is shown as selectable text. | Number is configured for the chosen region (Q1). |
| W3 | **Safety notice system** | Single source of safety copy (`SafetyCopy`) plus forbidden-phrase tests that fail the build on regression. | — |
| W4 | **Regional species reference library** | Bundled species JSON; search by common/scientific name; filter by active region; detail view with venom-risk field and mandatory "never approach" banner. | Small starter dataset; not exhaustive; needs expert review (Q5). No species photos bundled. |
| W5 | **Rescuer directory engine** | Region-scoped list, "Authorised" badge with source + last-verified date, expiry detection, one-tap call, "My contacts" kept separate and never badged authorised, honest empty state. | Ships with **no fabricated numbers**. Runtime directory is empty until verified contacts are supplied (Q3); tests use fixtures only. |
| W6 | **Location search (region picker)** | Offline search over a bundled region index (state → district/city), manual selection, persisted as the active region; drives species and rescuer filters. | Coverage limited to the bundled index; no GPS / "near me" location. |
| W7 | **Offline-first local persistence** | Settings, active region, personal contacts and (optional) encounter history stored on-device only. | Nothing synced or uploaded. |
| W8 | **Material 3 light + dark theme, accessibility** | System/light/dark theme, 200% text-scale safe layouts, contrast checks, semantic labels. | English only in the prototype. |

### Demo features (clearly labelled, not production claims)

| # | Feature | What the prototype does | Why it is demo-only |
|---|---|---|---|
| D1 | **Photo classification flow** | User picks a photo (file picker on web, gallery/camera picker on Android); a pure-Dart `DemoClassifier` decodes the image with the `image` package, computes simple colour/luminance statistics and returns either a `possible match` (low/very-low band only, never a precise percentage) or `unable to identify`. | No trained snake model exists in the repo, and on-device inference runtimes do not target the Chrome/web build used for screenshots. Every screen carries a **"Demo classifier — not a trained model"** chip. |
| D2 | **Camera capture on web** | Where the browser exposes only a file picker, "Add photo" opens the picker. | Browser platform limit; Android camera path is coded but cannot be built here (no Android SDK). |
| D3 | **"Near me" rescuer sorting / GPS** | Not built. Region is chosen manually. | Avoids location permission and implies precision the data does not have. |

A real model is a future adapter behind the `SnakeClassifier` interface
(`TfliteClassifier` placeholder, not enabled). Nothing in the UI or copy claims accurate
identification.

---

## 3. Screens and bottom navigation

**Bottom navigation (Material 3 `NavigationBar`, 5 destinations, Home first and default):**

| # | Destination | Screen(s) | One-line purpose |
|---|---|---|---|
| 1 | **Home** | HomeScreen | Emergency call + first aid entry + safety notice + active region chip. |
| 2 | **Identify** | IdentifyScreen → ResultScreen | Optional photo + demo classifier result with safety actions first. |
| 3 | **Species** | SpeciesLibraryScreen → SpeciesDetailScreen | Searchable, region-filtered reference library. |
| 4 | **Rescuers** | RescuerDirectoryScreen → RescuerDetailSheet | Authorised, region-filtered contacts + My contacts. |
| 5 | **Settings** | SettingsScreen → RegionSearchScreen | Theme, active region, content versions, disclaimers. |

**Additional non-tab screens/flows:**

| Screen | Purpose |
|---|---|
| FirstAidScreen | Offline step-by-step guidance, do/don't list, emergency call button, source/version footer. |
| RegionSearchScreen | Offline type-ahead over bundled regions; sets active region. |
| ResultScreen | Advisory demo result: safety notice + Call emergency + First aid **before** any candidate; "unable to identify" state. |

---

## 4. Data model and local persistence (offline-first)

All read-only content is bundled JSON under `Source-Code/assets/data/`. Bundled data is
loaded once into in-memory repositories; user state is small key-value data in
`shared_preferences` (works on web and Android, no backend).

| Model | Fields (dart) | Source |
|---|---|---|
| `Region` | `id, name, type (state/district), parentId?, emergencyNumber` | `assets/data/regions.json` |
| `Species` | `id, commonName, scientificName, family, venomRisk (medicallySignificant / notMedicallySignificant / unknown), regionIds[], safeIdCues[], notes` | `assets/data/species.json` |
| `Rescuer` | `id, name, organisation, phone, regionIds[], source, lastVerified (date), authorised` | `assets/data/rescuers.json` (runtime file empty until Q3) |
| `FirstAidContent` | `version, sourceName, sourceUrl, reviewDate, emergencyIntro, steps[], doNot[], disclaimer` | `assets/data/first_aid.json` |
| `ClassificationResult` | `status (possibleMatch / unableToIdentify / unavailable), candidates[{speciesId, band}], modelLabel, isDemo` | produced by classifier |
| `Encounter` | `id, createdAt, photoPath?, result?, regionId?, note?` | local store only |
| `AppSettings` | `activeRegionId?, themeMode, contactIds[]` | local store only |
| `PersonalContact` | `id, name, phone, note` | local store only ("My contacts") |

Key rules encoded in the model layer:
- `Species.venomRisk` is reference/medical-awareness information only. Every detail view
  renders the non-dismissible "Never approach, touch, or handle any snake" banner, and
  no label reads "safe" or "harmless".
- `Rescuer.authorised` can only be `true` for entries loaded from the curated asset.
  Personal contacts use a separate type and are never badged.
- Verification expiry: an entry whose `lastVerified` is older than 12 months is shown as
  "verification expired — confirm before relying on this contact".
- No network client exists in the dependency set. `url_launcher` is used only to hand a
  `tel:` number to the OS; if it cannot launch, the number is shown as text.

---

## 5. Theme and folder-by-folder `lib/` structure

Material 3 (`ColorScheme.fromSeed`) with light and dark themes, a warm amber/red safety
palette for emergency actions, and high-contrast text. `ThemeMode` follows system by
default and is overridable in Settings.

```
Source-Code/
├── pubspec.yaml                # deps: shared_preferences, url_launcher, image_picker, image
├── assets/data/                # bundled content (NOT top-level /assets, which is docs only)
│   ├── first_aid.json
│   ├── emergency_numbers.json
│   ├── regions.json
│   ├── species.json
│   └── rescuers.json
├── lib/
│   ├── main.dart               # bootstrap, load repositories, runApp
│   ├── app.dart                # MaterialApp, themes, routes/shell
│   ├── core/
│   │   ├── theme/app_theme.dart
│   │   ├── safety/safety_copy.dart            # single source of safety strings
│   │   ├── routing/app_shell.dart             # NavigationBar + IndexedStack
│   │   └── result.dart                        # small Ok/Err type for loaders
│   ├── data/
│   │   ├── models/             # region.dart, species.dart, rescuer.dart,
│   │   │                       # first_aid_content.dart, classification_result.dart,
│   │   │                       # encounter.dart, app_settings.dart, personal_contact.dart
│   │   ├── sources/asset_loader.dart          # rootBundle JSON loading
│   │   ├── sources/key_value_store.dart       # shared_preferences wrapper
│   │   └── repositories/
│   │       ├── content_repository.dart        # first aid + emergency numbers
│   │       ├── region_repository.dart
│   │       ├── species_repository.dart
│   │       ├── rescuer_repository.dart
│   │       ├── settings_repository.dart
│   │       └── encounter_repository.dart
│   ├── features/
│   │   ├── emergency/
│   │   │   ├── screens/home_screen.dart
│   │   │   ├── screens/first_aid_screen.dart
│   │   │   └── widgets/{emergency_call_button.dart, first_aid_step_tile.dart}
│   │   ├── identify/
│   │   │   ├── screens/{identify_screen.dart, result_screen.dart}
│   │   │   ├── services/{snake_classifier.dart, demo_classifier.dart}
│   │   │   └── widgets/{demo_badge.dart, candidate_tile.dart}
│   │   ├── species/
│   │   │   ├── screens/{species_library_screen.dart, species_detail_screen.dart}
│   │   │   └── widgets/species_tile.dart
│   │   ├── rescuers/
│   │   │   ├── screens/rescuer_directory_screen.dart
│   │   │   └── widgets/{rescuer_card.dart, verified_badge.dart, personal_contacts_section.dart}
│   │   ├── region/
│   │   │   ├── screens/region_search_screen.dart
│   │   │   └── widgets/region_chip.dart
│   │   └── settings/
│   │       └── screens/settings_screen.dart
│   └── shared/widgets/
│       ├── safety_notice.dart                 # non-dismissible banner
│       └── offline_badge.dart
└── test/
    ├── safety_copy_test.dart                  # forbidden phrases absent
    ├── first_aid_test.dart
    ├── species_repository_test.dart
    ├── rescuer_directory_test.dart            # expiry, badges, empty state
    ├── region_search_test.dart
    ├── demo_classifier_test.dart
    ├── identify_flow_test.dart                # safety actions precede candidate
    └── widgets/...                            # golden/layout tests
```

---

## 6. Milestones (each is one working, commit-ready increment)

Each milestone ends with: `flutter analyze` (0 errors) → `flutter test` (all pass, real
output) → run on Chrome → one real screenshot into `assets/screenshots/` → ask
`Commit these files?` → 2 commits (primary + `docs(changelog)`).

| Milestone | Delivers | Screenshot produced | Commit checkpoint |
|---|---|---|---|
| **M1 — Emergency shell and offline first aid** | Flutter project scaffold in `Source-Code/`; Material 3 light+dark theme; 5-tab `AppShell` with placeholder tabs; Home with emergency-call action, first-aid entry and safety notice; FirstAidScreen rendering bundled `first_aid.json`; `SafetyCopy` + forbidden-phrase tests. | `01-home-emergency.png` | 2 commits |
| **M2 — Regional species reference library** | `Species` model, bundled starter `species.json`, repository, search, active-region filter (default region), species detail with risk field + mandatory "never approach" banner, honest "no species listed for this region yet" state. | `02-species-library.png` | 2 commits |
| **M3 — Rescuer directory (engine + honest states)** | `Rescuer` model, `rescuers.json` loader (empty at runtime until data supplied), region-filtered cards, authorised badge with source + last-verified date, 12-month expiry handling, one-tap call with text fallback, "My contacts" separate section, empty-state pointing to emergency call/first aid. | `03-rescuer-directory.png` (honest empty state unless Q3 data is supplied) | 2 commits |
| **M4 — Region/location search, settings, persistence** | Offline `RegionSearchScreen` over bundled `regions.json`, active region persisted and wired to species + rescuers + emergency number, Settings (theme, region, content versions, disclaimers), `shared_preferences` persistence. | `04-region-search.png` | 2 commits |
| **M5 — Photo identification (demo classifier)** | IdentifyScreen with optional photo picker, `SnakeClassifier` interface + `DemoClassifier` (pure-Dart pixel statistics), RegionScreen result with persistent safety notice, "Demo" chip, "Call emergency services" and "First aid" actions visible **before** candidates, "unable to identify" fallback, permission-denied and ID-unavailable states. | `05-identify-result.png` | 2 commits |
| **M6 — Offline hardening, accessibility, final content** | Airplane-mode walkthrough, 200% text-scale fixes, contrast/semantics pass, emergency numbers display, saved-encounters/local history, updated first-aid source/version footer, safety checklist mapping INV/AC to screens and tests. | `06-first-aid-guidance.png` | 2 commits |

**Milestone sizing note:** if any milestone produces more than one coherent screen or
change set, it is split into two commit checkpoints (still within Step 4). No empty or
no-op commits are used to reach the target.

**Screenshot order (6 total):**

| File | Milestone | Shows |
|---|---|---|
| `01-home-emergency.png` | M1 | Home with emergency call, first aid entry, safety notice |
| `02-species-library.png` | M2 | Region-filtered species list |
| `03-rescuer-directory.png` | M3 | Rescuer directory with verified/empty state |
| `04-region-search.png` | M4 | Offline region search with results |
| `05-identify-result.png` | M5 | Demo result with safety actions before candidate |
| `06-first-aid-guidance.png` | M6 | Complete offline first-aid steps |

Screenshots are captured on `flutter run -d chrome --web-port=8080` per `PROMPT.md`; if
capture fails the changelog entry says "screenshot not captured".

---

## 7. Verification at each milestone

- `flutter analyze` → 0 errors (real pasted output).
- `flutter test` → all pass (real pasted output), including the safety tests below.
- Manual Chrome check of the new state; screenshot saved to `assets/screenshots/`.

**Safety tests that must exist by M6:**

| Test | Enforces |
|---|---|
| Forbidden-phrase scan over `lib/` and `assets/data/` result copy ("safe to approach", "harmless", "pick it up", "you can move it", etc.) | INV-1, AC-ID-2, AC-VR-1 |
| Result-screen widget test: safety notice + emergency call + first aid are rendered before any candidate, at small phone size | AC-ID-1, AC-ID-3, INV-4 |
| Fresh-start test with no network, no permissions, no onboarding: Home shows call + first aid; first aid opens offline | AC-FA-1, AC-OP-1 |
| Copy test: first aid opens with "call emergency services / get to hospital now" and contains no harmful actions | AC-FA-3, AC-FA-5 |
| Rescuer directory fixture tests: only curated entries badged authorised; expired entries flagged; empty directory shows no placeholder numbers | AC-RC-1/2/3/5 |
| Classifier tests: only `possibleMatch`/`unableToIdentify`, low bands only, no numeric certainty; unavailable engine leaves other tabs working | AC-ID-2, AC-ID-4, AC-ID-8 |
| Region persistence test: selected region survives restart and filters species/rescuers | W6 |

Tests use fixture data only for rescuer contacts. No test, screenshot or changelog
claims are fabricated.

---

## 8. Commit budget (target ≥ 20, no padding)

| Checkpoint | Commits |
|---|---|
| Step 1 audit | 2 |
| Step 2 implementation plan (this file) | 2 |
| Step 3 structure + first push | 2 |
| M1 … M6 | 12 |
| Step 5 final state | 2 |
| **Total** | **20** |

---

## 9. Risks and open questions

| # | Risk / open question | Current approach |
|---|---|---|
| Q1 | **Emergency number / region**: which country/regions and which emergency number(s)? | Default to a configurable number per region in `regions.json`; confirm before M1 copy is finalised. |
| Q2 | **First-aid source and review**: which named protocol/authority is cited and who signs off the wording? | Bundle a cited starter draft with `sourceName/sourceUrl/reviewDate` visible; needs human reviewer before release. |
| Q3 | **Verified rescuer contacts**: no real directory data exists in the repo. | Never invent phone numbers. Ship the engine + honest empty state; drop in real data when supplied. |
| Q4 | **Species data accuracy**: starter dataset is small and unreviewed. | Mark as reference summaries with sources; expert review needed; no species photos bundled to avoid licensing/accuracy issues. |
| Q5 | **Demo classifier may be mistaken for real AI.** | Persistent "Demo classifier — not a trained model" chip, low-band "possible match" wording only, "unable to identify" fallback, safety actions first. Real model is future work. |
| R1 | **Chrome vs Android**: screenshots run on Chrome; Android SDK is missing (`ANDROID_HOME` invalid), so APK/AAB release builds are blocked and will be reported as unavailable. | Build and verify web/analyze/test only; report honestly in Step 5. `image_picker` web behaviour and `url_launcher` `tel:` fallback to be verified in M5/M1. |
| R2 | **Keylogger**: no MSVC Build Tools (`cl.exe`), so keylogger is `NOT BUILT`; expected report is "source only, not built". | Run `check.ps1`, report honestly, never invent logs. |
| R3 | **No real Python**: `update_changelog.py` cannot run; `python` is the Store alias. | Either install real Python or apply the two-commit changelog workflow manually per `SKILL.md`; confirm preference. |
| R4 | **`git config user.email` unset** | Commits may need identity configured before the first checkpoint. |
| R5 | **No network in app**: package downloads still need network at build time (`flutter pub get`). | Acceptable at build time; runtime offline is tested in airplane mode. |
| R6 | **20-commit target with 6 milestones** | Budget allows exactly 20 if no milestone is split; splitting is preferable to padding and will be reported. |

---

## 10. What happens after approval

1. User approves this plan and answers Q1–Q3 if known (others can stay open with the
   stated defaults).
2. Commit checkpoint for `IMPLEMENTATION_PLAN.md` (2 commits via the changelog workflow).
3. Step 3: if `Source-Code/` still has only `README.md`, run
   `flutter create . --project-name snakesafe --org com.example --platforms=android,web`
   inside `Source-Code/`, create the `lib/` skeleton, verify `origin`, and push the first
   structure commit.
