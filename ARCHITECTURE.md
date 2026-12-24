# SnakeSafe — Project Architecture

> Status: **Draft for review**, companion to `IMPLEMENTATION_PLAN.md`. No app code exists yet.
> Applies to `Common-Template/Source-Code/` (Flutter project root).

---

## 1. Architecture at a glance

```
┌──────────────────────────── UI layer (features/) ────────────────────────────┐
│  Screens  ──►  feature widgets  ──►  shared widgets (SafetyBanner, …)         │
└───────────────────────────────────┬───────────────────────────────────────────┘
                                    │ reads state / calls intents
┌───────────────────────────────────▼───────────────────────────────────────────┐
│  State layer (state/) — ChangeNotifier controllers, one per feature            │
│  Emergency · Identify · Species · Directory · Region · Sightings · Settings    │
│  Each exposes an immutable view-state object with explicit Unknown /           │
│  Unavailable / Empty states. No BuildContext, no widgets, fully unit-testable. │
└───────────────────────────────────┬───────────────────────────────────────────┘
                                    │ depends on abstractions only
┌───────────────────────────────────▼───────────────────────────────────────────┐
│  Service layer (services/) — contracts + implementations                       │
│  Asset repositories · Local stores · DemoClassifier · PhotoPicker ·            │
│  DialerService · LocationService (optional) · Clock                            │
└───────────────┬───────────────────────────────────────┬───────────────────────┘
                ▼                                       ▼
   Bundled JSON (assets/data/, versioned)     shared_preferences (user state)
```

**Rules**

1. **One-way dependency:** UI → state → services → data. Models (`core/models/`) depend on
   nothing. Widgets never read assets, preferences or plugins directly.
2. **First aid and emergency calling never pass through the Identify, Species,
   Directory or Region state.** Home and FirstAid screens use only
   `SafetyContentController` and `DialerService` (plus an optional region number), so
   no photo, prediction, permission or network can delay them (INV-3, INV-4).
3. **No network client exists.** The only outbound intents are OS hand-offs
   (`tel:` via `url_launcher`, file picker, optional geolocation). There is no HTTP
   package in the dependency set.
4. **State management** uses Flutter built-ins: `ChangeNotifier` controllers created at
   bootstrap and injected through an `AppScope` `InheritedWidget`; UI rebuilds with
   `ListenableBuilder`. No third-party state-management or DI package is required.
5. **Everything injectable:** repositories, classifier, picker, dialer, clock and stores
   are abstract contracts, so tests use fakes/fixtures and never touch real plugins,
   files or the network.
6. **Safety copy is not a model field invented per screen.** Notices, forbidden-phrase
   lists and the first-aid CTA live in `core/safety/safety_copy.dart`, versioned with the
   safety content bundle, and are asserted by tests.

---

## 2. Folder structure

```
Source-Code/
├── pubspec.yaml
├── assets/
│   ├── data/                        # bundled, versioned read-only content
│   │   ├── safety_content.json      # first aid + safety notices + emergency number refs
│   │   ├── regions.json
│   │   ├── species.json
│   │   └── directory.json           # curated authorised rescuers (empty [] until supplied)
│   └── images/                      # app images if ever needed (none initially)
├── lib/
│   ├── main.dart                    # bootstrap: load content, build controllers, runApp
│   ├── app.dart                     # MaterialApp, themes, AppScope, AppShell
│   ├── core/
│   │   ├── models/                  # pure Dart models (section 3)
│   │   │   ├── value_state.dart
│   │   │   ├── content_source.dart
│   │   │   ├── region.dart
│   │   │   ├── safety_content.dart
│   │   │   ├── species_reference.dart
│   │   │   ├── prediction.dart
│   │   │   ├── rescuer_authorisation.dart
│   │   │   ├── directory_entry.dart
│   │   │   ├── sighting.dart
│   │   │   └── app_settings.dart
│   │   ├── safety/safety_copy.dart  # single source of safety strings + version
│   │   ├── theme/app_theme.dart     # Material 3 light + dark
│   │   ├── routing/
│   │   │   ├── app_shell.dart       # NavigationBar + IndexedStack (5 destinations)
│   │   │   └── routes.dart          # named routes for non-tab screens
│   │   ├── state/app_scope.dart     # InheritedWidget exposing controllers/services
│   │   ├── services/                # contracts only (section 4)
│   │   └── utils/clock.dart         # Clock contract + SystemClock
│   ├── data/
│   │   ├── asset_manifest.dart      # const asset paths + expected schemaVersions
│   │   ├── sources/
│   │   │   ├── asset_json_loader.dart      # rootBundle load + parse + schema check
│   │   │   └── prefs_key_value_store.dart  # shared_preferences wrapper
│   │   └── repositories/            # asset + prefs implementations of contracts
│   │       ├── asset_safety_content_repository.dart
│   │       ├── asset_region_repository.dart
│   │       ├── asset_species_repository.dart
│   │       ├── asset_directory_repository.dart
│   │       ├── prefs_sighting_repository.dart
│   │       └── prefs_settings_store.dart
│   ├── services/                    # platform adapters
│   │   ├── image_picker_photo_picker.dart
│   │   ├── demo_classifier.dart
│   │   ├── unavailable_classifier.dart    # real-model slot, reports unavailable
│   │   ├── url_launcher_dialer.dart
│   │   └── geolocator_location_service.dart  # optional, not on safety path
│   ├── state/                       # ChangeNotifier controllers (section 5)
│   │   ├── safety_content_controller.dart
│   │   ├── identify_controller.dart
│   │   ├── species_controller.dart
│   │   ├── directory_controller.dart
│   │   ├── region_controller.dart
│   │   ├── sightings_controller.dart
│   │   └── settings_controller.dart
│   └── features/
│       ├── emergency/
│       │   ├── screens/{home_screen.dart, first_aid_screen.dart}
│       │   └── widgets/{emergency_call_panel.dart, first_aid_step_tile.dart,
│       │                first_aid_do_not_list.dart}
│       ├── identify/
│       │   ├── screens/{identify_screen.dart, prediction_result_screen.dart}
│       │   └── widgets/{demo_classifier_badge.dart, safety_action_bar.dart,
│       │                prediction_candidate_tile.dart, unable_to_identify_panel.dart}
│       ├── species/
│       │   ├── screens/{species_library_screen.dart, species_detail_screen.dart}
│       │   └── widgets/{species_card.dart, venom_risk_label.dart}
│       ├── rescuers/
│       │   ├── screens/rescuer_directory_screen.dart
│       │   └── widgets/{directory_entry_card.dart, authorisation_badge.dart,
│       │                personal_contacts_section.dart}
│       ├── region/
│       │   └── widgets/{region_chip.dart, region_search_sheet.dart}
│       ├── sightings/
│       │   ├── screens/sightings_screen.dart
│       │   └── widgets/sighting_card.dart
│       ├── settings/screens/settings_screen.dart
│       └── shared/widgets/
│           ├── safety_banner.dart          # non-dismissible notice
│           ├── availability_notice.dart    # Unknown / Unavailable / Empty panels
│           ├── source_footer.dart          # content version, source, review date
│           └── offline_badge.dart
└── test/
    ├── models/                  # pure model + JSON parsing tests
    ├── services/                # fixture-based repository + classifier tests
    ├── state/                   # controller tests with fakes
    ├── safety/                  # forbidden phrases, result-screen ordering
    └── widgets/                 # golden/layout tests
```

---

## 3. Models (`core/models/`, pure Dart)

### 3.1 Explicit three-way values: known, unknown, unavailable

Every optional or externally supplied fact uses one sealed type instead of a bare
nullable, so "we don't know" and "the source is not available" can never be confused
with "no" or with an empty list:

```dart
sealed class ValueState<T> {
  const ValueState();
}
class Known<T> extends ValueState<T> { final T value; const Known(this.value); }
class Unknown<T> extends ValueState<T> { final String reason; const Unknown(this.reason); }
class Unavailable<T> extends ValueState<T> { final String reason; const Unavailable(this.reason); }
```

Meaning and minimum UI behaviour:

| State | Meaning | UI rule |
|---|---|---|
| `Known(v)` | Fact present from a recorded source | Render it with source/provenance where relevant. |
| `Unknown(reason)` | Not recorded / not supplied / not chosen / not yet verified | Neutral prompt ("Not recorded", "Not chosen", "Not verified"). **Never** treated as safe, authorised, zero-risk, or present. |
| `Unavailable(reason)` | Asset, plugin, permission or service needed to answer is missing/failed | Explicit "… unavailable" message with a safe fallback action (call emergency services / open first aid). Never blank, never fabricated. |

A collection state is separate: `LoadState<T>` = `loading | ready(T) | empty(reason) |
unavailable(reason)`. `empty` means the source worked and returned nothing; `unavailable`
means the source could not be read. Both are explicit UI states.

### 3.2 Supporting models

```dart
class ContentSource {
  final String name;           // publishing authority / curator
  final String documentTitle;
  final String? url;           // null => Unknown in UI ("source link not recorded")
  final String? documentVersion;
}

class EmergencyNumber {
  final String regionId;       // or '*' for a universal fallback if configured
  final String label;          // e.g. "Emergency services"
  final String number;         // validated digits/+ only; never invented at runtime
}

enum RegionType { state, district, city }

class Region {
  final String id;
  final String name;
  final RegionType type;
  final String? parentId;
  final ValueState<List<EmergencyNumber>> emergencyNumbers;
}
```

### 3.3 Species reference

```dart
/// Reference information for awareness only. Never an actionable safety verdict.
enum VenomRisk { medicallySignificant, notMedicallySignificant, unknown }

class SpeciesReference {
  final String id;
  final String commonName;
  final String scientificName;
  final ValueState<String> family;
  final VenomRisk venomRisk;                 // default unknown when absent in JSON
  final ValueState<List<String>> regionIds;  // Unknown("regional presence not recorded")
  final List<String> safeIdCues;             // cues visible from a safe distance only
  final ValueState<String> notes;
  final ContentSource source;
  final String contentVersion;
}
```

- `venomRisk == unknown` renders "Venom risk: unknown — treat as venomous".
- `notMedicallySignificant` renders with the fixed clause "still never approach, touch,
  or handle" and the detail screen always shows the safety banner.
- No field, label or serialised value may contain "safe", "harmless", "friendly",
  "handle", "catch" or "pick up".

### 3.4 Prediction (photo identification)

```dart
enum PredictionStatus { possibleMatch, unableToIdentify, unavailable }
enum MatchBand { low, veryLow }              // no numeric confidence is stored or shown

class PredictionCandidate {
  final String speciesId;
  final String commonName;
  final String scientificName;
  final MatchBand band;
}

class Prediction {
  final String id;
  final DateTime createdAt;
  final PredictionStatus status;
  final List<PredictionCandidate> candidates; // empty unless possibleMatch
  final String engineLabel;                   // e.g. "Demo colour-statistics classifier"
  final bool isDemo;                          // true for the prototype engine
  final String? unavailableReason;            // set only when status == unavailable
  final String safetyNoticeVersion;           // safety copy version shown with this result
}
```

Invariants (asserted by JSON/constructor validation and tests):
- `possibleMatch` ⇒ `candidates.isNotEmpty` and every candidate is `low` or `veryLow`.
- `unableToIdentify` / `unavailable` ⇒ `candidates` is empty; `unavailableReason` set
  only for `unavailable`.
- `isDemo` results are **always** displayed with the "Demo classifier — not a trained
  model" badge, the safety notice, and the call/first-aid actions **before** any
  candidate name (AC-ID-1, AC-ID-3).
- A prediction is never stored as, or converted into, a species fact. The result screen
  resolves candidate `speciesId` against the library as a *possible* reference only.
- When `status == unavailable`, the UI says identification is unavailable, that first
  aid and emergency calling still work, and shows those actions (AC-ID-8).

### 3.5 Rescuer authorisation

```dart
enum AuthorisationStatus {
  authorised,      // in the curated directory, verified, within validity
  unverified,      // listed but verification not completed
  revoked,         // withdrawn by the issuing body
  unknown,         // status or dates not recorded
  notApplicable,   // personal contact the user saved themselves
}

class RescuerAuthorisation {
  final AuthorisationStatus status;
  final ValueState<String> issuingBody;
  final ValueState<String> referenceId;
  final ValueState<ContentSource> source;
  final ValueState<DateTime> lastVerified;
  final ValueState<DateTime> validUntil;   // if unknown, 12-month rule from lastVerified

  bool isDisplayableAsAuthorised(DateTime now) =>
      status == AuthorisationStatus.authorised &&
      lastVerified is Known && !isExpired(now);

  bool isExpired(DateTime now); // now > validUntil, or now > lastVerified + 12 months
}
```

Rules:
- Only `authorised` **and** unexpired entries may carry the "Authorised rescuer" badge.
- `unknown`, `unverified`, `revoked` render as "Authorisation unknown / unverified /
  revoked — not shown as authorised" and **never** as authorised.
- Expired entries show "Verification expired — confirm before relying on this contact".
- `notApplicable` is the only status personal contacts can have (section 3.6).
- `lastVerified` unknown ⇒ treated as not displayable as authorised (Unknown ≠ valid).

### 3.6 Directory entry

```dart
enum DirectoryEntryKind { authorisedRescuer, personalContact }

class DirectoryEntry {
  final String id;
  final String displayName;
  final ValueState<String> organisation;
  final DirectoryEntryKind kind;
  final ValueState<String> phone;              // Unknown/Unavailable => no call button
  final ValueState<List<String>> regionIds;    // service area
  final RescuerAuthorisation authorisation;    // notApplicable for personal contacts
  final ValueState<ContentSource> source;
  final ValueState<String> notes;
  final ValueState<DateTime> updatedAt;

  DirectoryEntryKind get kind;                 // constructor enforces kind/status pairing
}
```

Directory-level state is `LoadState<List<DirectoryEntry>>`:
- `unavailable` (asset missing/unreadable) → "Rescue directory unavailable. Keep away
  from the snake and call emergency services." Call and first-aid actions remain.
- `empty` or zero entries for the active region → "No verified rescuers are listed for
  this region yet. Do not wait — call emergency services." **No placeholder numbers.**
- A personal contact never becomes `authorisedRescuer`; the model constructor rejects
  that pairing and a test covers it.

### 3.7 Sighting (local encounter log)

```dart
class GeoPoint {
  final double latitude;
  final double longitude;
  final double? accuracyMeters;
}

enum SightingPhotoSource { gallery, camera }

class SightingPhoto {
  final String localPath;        // never uploaded
  final SightingPhotoSource source;
  final DateTime addedAt;
}

class Sighting {
  final String id;
  final String schemaVersion;                       // e.g. "1"
  final DateTime createdAt;
  final DateTime? observedAt;                       // null => Unknown("time not recorded")
  final ValueState<String> regionId;                // Unknown("region not chosen")
  final ValueState<SightingPhoto> photo;            // Unknown("no photo added")
  final ValueState<Prediction> prediction;          // Unknown("not attempted") |
                                                    // Unavailable("classifier unavailable")
  final ValueState<GeoPoint> location;              // Unknown("location not shared") |
                                                    // Unavailable("location unsupported/denied")
  final ValueState<String> note;
  final String safetyContentVersion;                // version shown when recorded
}
```

Rules:
- A sighting can be saved with **everything unknown** — it is never a gate for first
  aid.
- A failed/unavailable prediction is stored as `Unavailable` with its reason, not as
  `possibleMatch` and not as a blank field, so history stays truthful.
- Sightings never record instructions or outcomes that imply handling/capturing the
  snake; the optional note is plain user text with a visible "do not approach the snake
  to add details" hint.
- Storage: JSON list in `shared_preferences` (small, web + Android compatible). If the
  store cannot be read/written, `SightingsState.unavailable` is shown; the rest of the
  app is unaffected.

### 3.8 Versioned safety content

```dart
class SafetyContentBundle {
  final String schemaVersion;            // structural shape, e.g. "1"
  final String contentVersion;           // informational, e.g. "2026.12-draft"
  final ContentSource source;            // authority the content is derived from
  final DateTime reviewDate;
  final ValueState<String> reviewer;     // Unknown("not yet clinically reviewed")
  final ValueState<DateTime> nextReviewDue;
  final String emergencyIntro;           // "Call emergency services / get to hospital now"
  final List<FirstAidStep> steps;
  final List<String> doNot;              // never cut, suck, ice, alcohol, etc.
  final String disclaimer;
  final List<SafetyNotice> notices;      // identification, directory, general
  final String emergencyNumberSetVersion;
}

class FirstAidStep { final int order; final String title; final String body; }
class SafetyNotice {
  final String id;          // e.g. "photo-id-advisory"
  final String version;     // part of contentVersion
  final String text;
  final bool nonDismissible; // true for photo-id and approach warnings
}

class EmergencyNumberSet {
  final String version;
  final ContentSource source;
  final List<EmergencyNumber> numbers;
}
```

Rules and states:
- The bundle is bundled as an asset and loaded at startup. Missing/corrupt asset or
  schema mismatch ⇒ `SafetyContentState.unavailable(reason)`. Home still renders the
  emergency call action; first aid shows "First-aid guidance could not be loaded — call
  emergency services now." Tests fail the build if the asset is missing or violates
  forbidden-phrase rules (AC-FA-4, AC-FA-5).
- `reviewer` is `Unknown` until a named reviewer records sign-off; the footer shows
  "Not yet clinically reviewed" plus source and review date. This is shown honestly,
  never hidden.
- `Prediction.safetyNoticeVersion` and `Sighting.safetyContentVersion` pin which
  version was displayed at the time.
- `EmergencyNumber` resolution: active region `Known` with a number ⇒ use it; region
  `Unknown` ⇒ prompt "Choose your region to show the local emergency number" (never
  guess a number); region has none / set `Unavailable` ⇒ the configured fallback is
  shown only if the bundle defines one, otherwise the prompt stands.

---

## 4. Service contracts (`core/services/`)

| Contract | Methods (sketch) | Prototype implementation | Failure surfaced as |
|---|---|---|---|
| `SafetyContentRepository` | `Future<ValueState<SafetyContentBundle>> load()` | `AssetSafetyContentRepository` | `Unavailable(reason)` |
| `RegionRepository` | `load()`, `search(query)`, `byId(id)` | `AssetRegionRepository` | `LoadState.unavailable` |
| `SpeciesRepository` | `loadAll()`, `forRegion(regionId)`, `byId(id)` | `AssetSpeciesRepository` | `LoadState.unavailable` |
| `DirectoryRepository` | `load()`, `forRegion(regionId)`, `personalContacts()` | `AssetDirectoryRepository` + local store | `LoadState.unavailable` / `empty` |
| `SightingRepository` | `list()`, `save(Sighting)`, `delete(id)` | `PrefsSightingRepository` | `Unavailable` on store error |
| `SettingsStore` | `read()`, `write(AppSettings)` | `PrefsSettingsStore` | falls back to defaults; never blocks safety UI |
| `SnakeClassifier` | `Future<Prediction> classify(Uint8List bytes, {String? regionId})` | `DemoClassifier`; `UnavailableClassifier` for the real-model slot | `PredictionStatus.unavailable` |
| `PhotoPicker` | `Future<ValueState<PickedPhoto>> pick(PhotoSource source)` | `ImagePickerPhotoPicker` | `Unavailable("permission denied")` / cancel ⇒ `Unknown("no photo chosen")` |
| `DialerService` | `Future<DialerOutcome> dial(String number)` | `UrlLauncherDialer` | `DialerOutcome.noHandler / failed` ⇒ UI shows number as selectable text |
| `LocationService` (optional) | `Future<ValueState<GeoPoint>> current()` | `GeolocatorLocationService` | `Unavailable` / `Unknown`; never requested by safety flows |
| `Clock` | `DateTime now()` | `SystemClock` | tests inject a fixed clock |

`DialerOutcome` and the picker/classifier results are explicit result types, not
exceptions leaking into widgets. No repository performs network I/O.

---

## 5. State layer (`state/`, `ChangeNotifier`) and UI states

| Controller | Public view state (explicit cases) | Used by |
|---|---|---|
| `SafetyContentController` | `loading` · `ready(bundle, emergencyNumberForActiveRegion)` · `unavailable(reason)` | Home, FirstAid, Settings |
| `RegionController` | `noneSelected` (Unknown) · `selected(region)` · `indexUnavailable(reason)`; plus transient `search(query)` results (`ready` / `empty` / `unavailable`) | Region sheet, Species, Directory, Home |
| `SpeciesController` | `loading` · `ready(all, visibleForRegion, filterActive)` · `emptyForRegion(regionId)` · `unavailable(reason)` | SpeciesLibrary, SpeciesDetail |
| `DirectoryController` | `loading` · `ready(entries, authorisedCount, expiredCount, personal)` · `emptyForRegion(regionId)` · `unavailable(reason)` | RescuerDirectory |
| `IdentifyController` | `idle` · `picking` · `analysing` · `result(Prediction)` · `cancelled` (Unknown) · `unavailable(reason)` (permission / picker / classifier) | Identify, PredictionResult |
| `SightingsController` | `loading` · `ready(list)` · `empty` · `unavailable(reason)` | Sightings screen, saved from result |
| `SettingsController` | `ready(AppSettings)` (theme, optional share-location default off) | Settings, app theme |

**State rules**

- Safety actions are stateless with respect to the above: `EmergencyCallPanel` and
  `FirstAid` entry are rendered from `SafetyContentController` only (plus optional
  region number), so Identify/Species/Directory being `unavailable` can never remove
  them.
- Any `unavailable` state renders `AvailabilityNotice.unavailable(...)` with a safe
  fallback button (Call emergency services, Open first aid, Retry where meaningful).
- Any `Unknown` display uses neutral wording; no screen converts `Unknown` into a
  positive safety, authorisation or confidence claim.
- UI widgets are dumb: they receive immutable view data and callbacks and hold only
  ephemeral presentation state (scroll position, text-field focus, expanded tile).

---

## 6. Assets and content pipeline

| Asset | Format | Version fields | Notes |
|---|---|---|---|
| `assets/data/safety_content.json` | JSON object | `schemaVersion`, `contentVersion`, `reviewDate`, `source`, `notices[].version` | Highest care: reviewed wording, forbidden-phrase test on load and in CI. |
| `assets/data/regions.json` | JSON object `{schemaVersion, source, version, regions[]}` | `schemaVersion`, `version` | Offline region index; coverage limited to bundled entries. |
| `assets/data/species.json` | JSON object `{schemaVersion, contentVersion, source, species[]}` | `schemaVersion`, `contentVersion` | Starter reference set; `venomRisk` defaults to `unknown` if omitted. |
| `assets/data/directory.json` | JSON object `{schemaVersion, version, entries[]}` | `schemaVersion`, `version` | **Empty `entries` until verified data is supplied.** No generated or placeholder numbers. |
| `assets/data/emergency_numbers.json` (optional split) | JSON object | `version`, `source` | May live inside `safety_content.json`; one source of truth only. |

- Declared in `Source-Code/pubspec.yaml` under `flutter: assets:` (top-level
  `Common-Template/assets/` is documentation only: screenshots and READMEs, never
  bundled into the app).
- `asset_manifest.dart` holds the exact paths and expected `schemaVersion`. The loader
  (`asset_json_loader.dart`) treats a missing file, JSON error, wrong schema version or
  validation failure as `Unavailable(reason)` — never a crash and never an empty
  "success".
- Each loader validates invariants at parse time (section 3); invalid records are
  dropped and reported, and a bundle with zero valid records is `unavailable`, not
  `empty`.
- No bundled species photographs initially (licensing/accuracy); identification flow
  uses the user's own optional photo locally, never stored in the repository.

---

## 7. Safety-relevant data flow

```
Bite / encounter
   ├─ Home  ──► EmergencyCallPanel ──► DialerService.dial(number) ──► tel: dialer
   │                                    └─ noHandler/failed ⇒ show number as text
   ├─ Home  ──► FirstAidScreen ◄── SafetyContentController (bundled JSON, offline)
   │                 (no Identify / Species / Directory / Region / network involved)
   ├─ Rescuers ──► DirectoryController ──► AssetDirectoryRepository (+ local contacts)
   │                 └─ authorised badge only if status == authorised && not expired
   ├─ Species ──► RegionController ──► SpeciesController ──► SpeciesLibrary/Detail
   └─ Identify (optional) ──► PhotoPicker ──► SnakeClassifier (DemoClassifier)
                 └─ Prediction (possibleMatch | unableToIdentify | unavailable)
                      └─ ResultScreen: SafetyBanner → Call → First aid → candidates
```

The Identify branch is drawn last on purpose: nothing above it depends on it.

---

## 8. Architecture-level tests

| Area | Tests |
|---|---|
| Models | `ValueState` JSON parsing; unknown/unavailable round-trips; `Prediction` invariants; `RescuerAuthorisation.isDisplayableAsAuthorised` with fixed clock (authorised, expired, unverified, unknown, revoked, personal); `DirectoryEntry` rejects personal+authorised pairing. |
| Services | Asset loaders with missing/corrupt/wrong-schema fixtures ⇒ `Unavailable`; species/directory filters; store failures ⇒ `Unavailable`. |
| State | Each controller's loading/ready/empty/unknown/unavailable transitions using fakes; identify controller maps picker cancel → `cancelled`, permission denied → `unavailable`, classifier unavailable → `Prediction.unavailable`. |
| Safety | Forbidden-phrase scan over `lib/` + `assets/data/`; result-screen order test (notice + call + first aid before candidate); error/unavailable states never remove emergency/first-aid actions. |
| Widgets | Unavailable/empty/unknown panels render the required copy and fallback actions; golden checks at 200% text scale and small phone size. |

This file complements `IMPLEMENTATION_PLAN.md`; milestone allocations (M1–M6) remain
unchanged. Model names here are the source of truth for the Step 3 skeleton.
