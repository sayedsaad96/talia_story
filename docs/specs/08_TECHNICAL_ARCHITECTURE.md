# Talia's Story — Technical Architecture

## 1. Technical goal

Build a stable, local-first Flutter MVP that can later add a backend/CMS without forcing an early infrastructure burden.

## 2. Recommended stack

- Flutter stable channel.
- Dart latest stable compatible with Flutter.
- State management: **Cubit/BLoC**.
- Navigation: GoRouter.
- Dependency injection: lightweight manual DI or GetIt if needed.
- Local persistence: Isar/Drift/Hive-class solution selected after current package-health review at implementation time.
- Preferences: SharedPreferences-class package only for small settings.
- Purchases: platform IAP or RevenueCat-class abstraction when monetization is enabled; verify current SDKs before implementation.
- Analytics: privacy-conscious analytics, optional in development.

Do not pin package versions in this document; implementation agent must verify current stable compatible releases.

## 3. Architecture style

Feature-first Clean Architecture, without excessive ceremony.

Suggested structure:

```text
lib/
  app/
    app.dart
    router/
    theme/
    localization/
  core/
    errors/
    logging/
    utils/
    widgets/
  features/
    onboarding/
      data/
      domain/
      presentation/
    home/
    library/
    series/
    story_details/
    reader/
    favorites/
    parent_settings/
    premium/
  content/
    models/
    parser/
    validators/
```

## 4. Local-first content model

MVP content may be shipped as versioned JSON/YAML + assets bundled with the app, with optional downloadable packs later.

### Story entity

```dart
class Story {
  final String id;
  final String slug;
  final String title;
  final StoryLanguage language;
  final AgeBand ageBand;
  final Duration estimatedDuration;
  final String seriesId;
  final String coverAsset;
  final String description;
  final List<String> characterIds;
  final List<StoryPage> pages;
  final String endQuestion;
  final StoryActivity? activity;
  final bool isPremium;
  final int version;
}
```

### Story page

```dart
class StoryPage {
  final String id;
  final String imageAsset;
  final String text;
  final PageLayoutType layout;
  final ParentCue? parentCue;
  final List<SoundCue> soundCues;
}
```

## 5. Dual-edition modeling

Do not duplicate unrelated metadata blindly. Recommended:

```text
story_group_id: door_end_of_corridor
editions:
  - story_id: door_end_of_corridor_egy
    language: egyptian_arabic
  - story_id: door_end_of_corridor_msa
    language: msa_simplified
```

Art sequence can be shared where text-safe layout allows.

## 6. Local user state

Store:
- onboarding complete.
- age preference.
- language preference.
- favorites.
- reading progress per story.
- completion count.
- last read timestamp.
- downloaded pack state.
- entitlement cache if purchases are enabled.

Avoid storing child full name, exact birth date, or sensitive profile data in MVP.

## 7. Content validation

Build a validator that runs in tests/development to check:
- unique IDs.
- existing asset paths.
- non-empty titles/pages.
- valid language mode.
- valid age band.
- page order.
- optional cue schema.
- dual-edition relationship correctness.

A broken story should fail CI/content tests before release.

## 8. Reader performance

- Precache next/previous image.
- Downscale images to target device needs.
- Avoid decoding print-resolution assets on mobile.
- Keep text separate from raster art when possible for accessibility and language editions.
- Cache parsed story models.
- Measure memory with long stories and repeated navigation.

## 9. Backend strategy

### MVP recommendation
No backend required for core reading if:
- content ships with app.
- preferences/history are local.
- no account sync is needed.

### Add backend when one of these becomes real
- weekly content releases without app updates.
- subscriptions require cross-device account sync.
- content CMS/editorial team grows.
- remote feature flags.
- user cloud backup.

At that point evaluate Supabase/Firebase/custom API based on real needs and operating cost.

## 10. Content update options

### V1 — Bundled content
Simplest and most reliable.

### V1.5 — Signed downloadable content manifest
App downloads approved story packs/assets from storage/CDN. Story metadata carries version/hash.

### V2 — CMS/backend
Editors publish through controlled admin interface with validation and staged release.

## 11. Testing strategy

### Unit
- filters.
- recommendation logic.
- story parser.
- progress calculations.
- dual-edition mapping.

### Widget
- story cards.
- language badges.
- reader templates.
- empty/error states.

### Integration
- onboarding → first story → completion.
- resume reading.
- favorite persistence.
- dual edition switch.
- offline startup.

### Golden tests
Use selectively for critical reader layouts and RTL regression.

## 12. Security/privacy

- No secrets in client repository.
- No child-targeted ad SDK in MVP.
- External links behind parent gate.
- Validate remote content before rendering if remote packs are introduced.
- Minimize analytics identifiers.

## 13. CI quality gate

Before merge/release:
- `flutter analyze`
- formatting check
- unit/widget tests
- content-schema validation
- asset reference validation
- build Android debug/release candidate

## 14. Engineering principles

- No hard-coded UI text.
- No business logic in widgets.
- Cubits expose meaningful states, not dozens of booleans.
- Use immutable domain models.
- Avoid premature generic repositories when only one implementation exists.
- Keep reader highly testable.
- Measure before optimizing, but design image handling correctly from day one.
