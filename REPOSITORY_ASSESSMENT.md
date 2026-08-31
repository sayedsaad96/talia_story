# Repository Assessment — Talia's Story

**Purpose:** Ground truth of the current codebase and docs before expanding story content and adding scene-by-scene illustrations, per the upgrade brief. This file corrects a few assumptions in the brief against what is actually in the repository today.

## 1. Documentation reality check

`docs/specs/` contains exactly:

```
00_README.md
01_PRODUCT_STRATEGY.md
02_MVP_SCOPE.md
03_PRD.md
04_BRAND_AND_STORY_UNIVERSE_BIBLE.md
05_CONTENT_AND_LANGUAGE_GUIDE.md
06_STORY_CATALOG_V1.md
07_UX_UI_BRIEF.md
08_TECHNICAL_ARCHITECTURE.md
09_EXECUTION_ROADMAP.md
```

`10_MASTER_IMPLEMENTATION_PROMPT.md` (referenced by `00_README.md`) and `11_PRIVACY_STORE_COMPLIANCE.md` (referenced by the upgrade brief) **do not exist in the repo**. There is no privacy/compliance doc to consult. This assessment and the plan proceed without them; if/when a real `11_PRIVACY_STORE_COMPLIANCE.md` is added, the "no child data collection / local-first" posture described below already satisfies the spirit of it (no accounts, no analytics IDs, no ad SDKs, only local Hive storage of preferences/favorites/progress).

## 2. Persistence layer: Hive, not Drift

The upgrade brief's "Technical Constraints" section states the project uses **Drift**. It does not — the app was built with **Hive** (`hive` + `hive_flutter`), per `08_TECHNICAL_ARCHITECTURE.md` §2, which explicitly leaves the choice open ("Isar/Drift/Hive-class solution selected after current package-health review at implementation time"). Hive is already wired end-to-end:

- `lib/core/storage/hive_boxes.dart` — box names + `Hive.initFlutter()` bootstrap.
- `lib/user/repositories/user_state_repository.dart` — preferences, favorites, reading progress, reading history, all as plain `Map`/`List` values in four Hive boxes (no generated adapters).

**Decision for this task:** keep Hive. Migrating to Drift is a database-engine change unrelated to "longer stories + illustrations," it is expressly discouraged by the brief's own rule ("Do not break existing architecture conventions"), and Hive is not on the brief's ban-list (only Isar, Riverpod, Firebase Analytics-by-default, and ad SDKs are banned — all of which are already respected). This is flagged as an explicit assumption resolution, not an oversight.

State management is **Cubit/BLoC only** (`flutter_bloc`), navigation is **GoRouter**, architecture is **feature-first Clean Architecture** — all of this already matches the brief and is preserved unchanged.

## 3. Current content model

Location: `lib/content/models/`.

```
Story
 ├─ id, slug, title
 ├─ language (StoryLanguage: egyptian_arabic | msa_simplified)
 ├─ ageBand (4_5 | 6_7 | 8_plus)
 ├─ estimatedDuration (Duration, from estimated_minutes)
 ├─ seriesId, coverAsset, description, characterIds, themes
 ├─ pages: List<StoryPage>            ← the "scenes"
 ├─ endQuestion, activity (StoryActivity?)
 ├─ isPremium, version
 └─ storyGroupId (dual-edition link, see StoryGroup)

StoryPage (today's "scene")
 ├─ id
 ├─ imageAsset      -- semantic key, NOT a real file path yet
 ├─ text
 ├─ layout (PageLayoutType: full_illustration_text | top_illustration_bottom_text |
 │                          text_over_image | comic_two_scene)
 ├─ parentCue: ParentCue? { text }
 └─ soundCues: List<SoundCue> { soundId, label }
```

Dual-edition stories are modeled as **two separate `Story` records** (one `egyptian_arabic`, one `msa_simplified`) linked by a `StoryGroup` (`lib/content/models/story_group.dart`) that stores `story_group_id` + the two edition ids. This is intentional (per `08_TECHNICAL_ARCHITECTURE.md` §5) and is preserved.

Content ships as **bundled JSON**, not generated/compiled Dart:

```
assets/content/series.json         -- 4 series
assets/content/characters.json     -- 6 characters (laila, salim, felfel, ammo_fawzy, teta_nawal, yousef)
assets/content/story_groups.json   -- 6 dual-edition links
assets/content/stories_index.json  -- ordered list of all story ids to load
assets/content/stories/*.json      -- one file per Story record (36 files today)
```

`lib/content/parser/content_loader.dart` reads these via `AssetBundle`, and `lib/content/validators/content_validator.dart` cross-checks referential integrity (duplicate ids, dangling series/character/group references). `lib/content/repositories/content_repository.dart` loads once and caches in memory for the app session. This pipeline is solid and **does not need to change structurally** — it just needs the `Story`/`StoryPage` schema extended (image prompts, alt text, mood hints) and more/longer content fed into it.

### Current catalog state (from the previous implementation pass)

All **30 launch titles / 36 editions** from `06_STORY_CATALOG_V1.md` exist as metadata. Of these, **8 editions (6 titles) have real page content** and are actually readable; the other 28 editions have `pages: []` and are shown in the UI as "قريباً" (coming soon) — browsable, not readable. This matches the roadmap's phased content-production gate (`09_EXECUTION_ROADMAP.md` Phase 4), but the 8 existing readable stories are **short** by this task's new length targets (roughly 150–350 words / 6–8 tiny pages) and must be rewritten longer per the brief.

Readable today: `story_001`, `story_002`, `story_003` (Egyptian Arabic), `story_013` (MSA), `story_025_egy`/`story_025_msa`, `story_029_egy`/`story_029_msa` (dual editions).

## 4. Current reader UI

`lib/features/reader/presentation/`:

- `reader_screen.dart` — `PageView.builder` over `story.pages`, tap-to-toggle chrome (close button, linear progress bar, text-size menu), a "finish" CTA on the last page, exit-confirmation dialog, resume-from-progress, wakelock while reading.
- `story_page_view.dart` — renders one of 4 page templates (`_FullIllustrationText`, `_TopIllustrationBottomText`, `_TextOverImage`, `_ComicTwoScene`), each composing a `PlaceholderArt` illustration + a text panel + an optional parent-cue chip.
- `lib/core/widgets/placeholder_art.dart` — **no real images exist anywhere in the app**. Every cover and every page renders a deterministic gradient-and-icon placeholder keyed by a semantic string (`imageAsset`/`coverAsset`). This was a deliberate MVP decision (see its doc comment) so nothing ever shows a broken image.

**Limitations relative to this task's goals:**

1. `StoryPage` has no field for an *illustration prompt* (needed for AI image generation) or *alt text* (needed for accessibility once real images exist) or a *scene title* (useful for editorial/QA and for a scene-thumbnail rail).
2. `PlaceholderArt` has no path to actually display a real generated image file — it only ever draws a gradient. There's no "prefer a real asset if the file exists, else placeholder" fallback logic anywhere.
3. `mood_hint` / SFX are modeled (`SoundCue`) but the brief wants a distinguishable **mood hint** independent of sound (e.g. "warm, curious" for illustration tone) vs. today's audio-only `SoundCue`.
4. The reader has no **scene index/thumbnail strip**, only a thin linear progress bar — the brief asks for a clearer page/scene indicator.
5. Story content itself (the 8 readable editions) is short: 6–8 tiny pages of 1–2 sentences each, well under the brief's new word-count targets.
6. There is no illustration-prompt documentation, no character visual guide, and no asset-naming convention anywhere in the repo — none of this existed before this task.
7. `estimated_minutes` is hand-entered editorial metadata, not derived from word count. The brief asks for `estimated_reading_minutes` — this already exists as a field; it is not *computed*, which is fine for hand-authored content but worth automating once story text is finalized (flagged as a nice-to-have, not blocking).

## 5. What must change (summary)

| Area | Change |
|---|---|
| `StoryPage` model | Add `sceneTitle`, `imagePrompt`, `altText`, `moodHint` fields; keep `imageAsset` as the resolved-asset key |
| `PlaceholderArt` | Add real-asset-first fallback (`Image.asset` if the file exists in the bundle, else the existing gradient placeholder) |
| Reader UI | Add a scene-progress dot/thumbnail strip, larger illustration area, "ask your child" / "fun voice cue" chip variants, smoother long-text handling |
| Content | Rewrite the 6 already-readable titles (8 editions) into longer, richer, scene-structured stories; add 1 more full MSA title so the "2 MSA" Stage-1 requirement is met from real content rather than reusing an already-counted title |
| New docs | `STORY_EXPANSION_AND_ILLUSTRATION_PLAN.md`, `CHARACTER_VISUAL_PROMPT_GUIDE.md`, `ILLUSTRATION_PROMPTS_LIBRARY.md`, `ASSET_NAMING_GUIDE.md`, `IMPLEMENTATION_REPORT.md` |
| Asset folders | `assets/images/stories/<slug>/cover.webp`, `.../scene_XX.webp` placeholders + a manifest, so the generation workflow has a real target directory structure |

See `STORY_EXPANSION_AND_ILLUSTRATION_PLAN.md` for the phased execution plan.
