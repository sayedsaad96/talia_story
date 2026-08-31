# Story Expansion & Illustration Plan — Talia's Story

Companion to `REPOSITORY_ASSESSMENT.md`. This is the execution plan for turning short placeholder-illustrated stories into longer, scene-structured, illustration-ready stories, and updating the Flutter reader to display them well.

## Assumptions

1. **Persistence stays on Hive**, not Drift (see assessment §2). No database migration is in scope.
2. **No image-generation API is called from this environment.** I cannot invoke Midjourney/DALL·E/Stable Diffusion/etc. from here. Deliverable is the **full prompt library + asset pipeline + placeholder files**, ready for a human or an external generation job to drop real `.webp` files into the documented paths. This satisfies the brief's own fallback instruction: *"If you cannot generate the final images directly inside the coding environment, then you must still build the full system and provide the prompts and file structure ready for generation."*
3. **Stage 1 covers 6 titles** (the brief's minimum): 2 Egyptian Arabic singles, 2 MSA singles, 2 dual-edition pairs. The 3 existing Egyptian singles (`story_001/002/003`) are consolidated to 2 fully-rewritten + 1 kept as a smaller bonus rewrite (all three are upgraded in practice since the marginal cost is low and leaving one inconsistent with the new bar would hurt quality). Because only one MSA single (`story_013`) previously had content, a second MSA single (`story_015`, currently a metadata-only stub) is written from scratch to genuinely satisfy "2 MSA."
4. Existing `imageAsset` semantic keys are preserved as the **filename stem** so no story JSON needs to change again once real art lands — only files need to be dropped in.
5. Word-count targets follow the brief exactly: age 4–5 → 500–800 words; age 6–8 → 800–1400 words; short/quick stories floor at 350–450 words; main-feature stories target 1000–1600 words. Scene counts: 5 minimum, 6–10 recommended, 8–12 for hero-length stories.

## Risks

| Risk | Mitigation |
|---|---|
| Expanding 6 stories plus full documentation in one pass is a lot of creative + engineering work; quality could suffer under time pressure | Depth over breadth: fully do 6 titles (8 editions) to a high bar rather than shallowly touching many; document the repeatable pattern for the rest (Stage 2) instead of rushing weak content for all 30 |
| Schema change to `StoryPage` could break the content validator/loader or existing tests | New fields are **additive and optional** (`sceneTitle`, `imagePrompt`, `altText`, `moodHint`), so existing 28 stub stories and all existing tests keep passing unchanged |
| `PlaceholderArt` real-asset fallback could throw if an asset path doesn't exist in the bundle | Use `precacheImage`/`AssetImage` failure handling via `Image.asset` + `errorBuilder`, so a missing file always degrades to the existing gradient placeholder rather than crashing (already a hard requirement in `03_PRD.md` §10) |
| Longer story text could overflow the reader's fixed-height text panels on small phones | Panels already use `SingleChildScrollView`; verify manually and, where a panel is a fixed-height bottom overlay (`fullIllustrationText`, `textOverImage`), cap panel height with `ConstrainedBox` + internal scroll rather than letting it grow unbounded |
| No real assets exist, so "cover image / scene image" requirements could look unfinished | Ship deterministic placeholder `.webp`-shaped folder structure + a manifest (`assets/images/manifest.json`) documenting exactly which file goes where, so the moment art is generated, dropping files in is the only remaining step |

## Phase-by-phase plan

### Phase 1 — Understand ✅ (this pass)
`REPOSITORY_ASSESSMENT.md` written.

### Phase 2 — Plan ✅ (this pass)
This document.

### Phase 3 — Content schema updates

Files:
- `lib/content/models/story_page.dart` — add `sceneTitle` (String?), `imagePrompt` (String?), `altText` (String?), `moodHint` (String?).
- `lib/content/models/story.dart` — no structural change needed (already has `coverAsset`, `pages`, `endQuestion`, `activity`); add a doc comment cross-referencing the new scene fields.
- No changes to `StoryGroup`, `Series`, `Character`, `ContentBundle`, `ContentLoader`, `ContentValidator` — the existing pipeline already generalizes.

### Phase 4 — Story rewriting (Stage 1: 6 titles / 8 editions)

Rewritten in place (same `story_xxx.json` files, same ids/slugs so favorites/progress/history and routes for existing users stay valid):

| File | Title | Language | Age | New scenes | New word count (approx) |
|---|---|---|---|---|---|
| `story_001.json` | سر الشجرة الكبيرة | Egyptian Arabic | 6–7 | 10 | ~1150 |
| `story_002.json` | فلفل والسمكة المستحيلة | Egyptian Arabic | 4–5 | 7 | ~560 |
| `story_003.json` | اختراع عم فوزي اللي ما بيقفش | Egyptian Arabic | 6–7 | 9 | ~1000 |
| `story_013.json` | القارب الذي اتبع القمر | MSA | 6–7 | 9 | ~1050 |
| `story_015.json` | النحلة التي نسيت الطريق | MSA | 4–5 | 7 | ~600 |
| `story_025_egy.json` / `story_025_msa.json` | باب آخر الممر | dual | 6–7 | 10 | ~1250 each |
| `story_029_egy.json` / `story_029_msa.json` | يوم اختفت الكهرباء | dual | 6–7 | 9 | ~1000 each |

Every rewritten scene gets: `id`, `image_asset` (kept/extended from the existing semantic key), `layout`, `text`, and the new `scene_title`, `image_prompt`, `alt_text`, `mood_hint`; `parent_cue` and `sound_cues` kept/expanded where they add value (max ~1 per scene, per `05_CONTENT_AND_LANGUAGE_GUIDE.md` §5).

`story_015.json` moves from a metadata-only stub (`pages: []`) to a fully readable story — this flips one more title from "قريباً" to readable, on top of the 6 already-readable ones, for **7 fully-readable titles / 9 readable editions** after this pass.

### Phase 4b — Stage 2 pattern for the remaining stories

Documented (not fully executed) in `IMPLEMENTATION_REPORT.md` and via the schema + one worked dual-edition example: the same fields, the same scene-count/word-count targets, the same prompt format apply uniformly to the other 23 titles. No code changes are needed to support them — only content authoring, which is intentionally sequenced after this system is proven on 6 titles (mirrors `09_EXECUTION_ROADMAP.md` Phase 4's own "prove the pipeline before scaling" gate).

### Phase 5 — UI implementation

Files:
- `lib/core/widgets/placeholder_art.dart` — add optional `imagePath` param; if provided, try `Image.asset(imagePath, errorBuilder: ...)` first, falling back to the existing gradient+icon render on any load failure or when `imagePath` is null.
- `lib/core/utils/image_asset_resolver.dart` (new) — resolves `Story.coverAsset`/`StoryPage.imageAsset` keys to `assets/images/stories/<key>.webp` (flat directory, per `ASSET_NAMING_GUIDE.md`).
- `lib/features/reader/presentation/story_page_view.dart` — pass a resolved image path into each layout's `PlaceholderArt`; add scene-title chip and richer mood/parent-cue chip variants (🎭 fun-voice, ❓ ask-your-child, 😄 funny-moment, 🤔 what-do-you-think) driven by `moodHint`/`parentCue`.
- `lib/features/reader/presentation/reader_screen.dart` — replace the thin `LinearProgressIndicator` with a scene-dot indicator (bounded-width row of dots, current scene highlighted) that also works for 12-scene stories without overflowing; keep the existing tap-to-reveal chrome, exit-confirm, resume, and wakelock behavior unchanged.
- `lib/features/story_details/presentation/story_details_screen.dart` — resolve the story's real cover image the same way (fallback-safe), unchanged otherwise.

No new dependencies are required (`Image.asset` is Flutter core).

### Phase 6 — Asset workflow

- `assets/images/stories/` — **flat** directory (matches the brief's own naming example): `story_<slug>_cover.webp` + `story_<slug>_scene_NN.webp` per story. A handful of tiny valid placeholder `.webp` files are checked in for the Stage-1 stories so the directory is real and testable; the rest are documented but not yet generated.
- `assets/images/manifest.json` — machine-readable list of every expected image path, its prompt, and its generation status (`pending`/`generated`), so a future generation job (human or scripted) has a single source of truth of what's left to produce.
- `pubspec.yaml` — add `assets/images/stories/` to the Flutter asset bundle.
- `ILLUSTRATION_PROMPTS_LIBRARY.md` and `CHARACTER_VISUAL_PROMPT_GUIDE.md` — human-readable versions of the same prompts, organized for copy-pasting into an image generation tool.

### Phase 7 — QA

- `flutter analyze` — must stay clean (only pre-existing stylistic `info` lints allowed).
- `flutter test` — full existing suite must keep passing unmodified assertions (content bundle counts, validator, recommendation engine, reader/story widgets) plus new assertions for the extended scene fields and the fallback-art widget.
- Manual review checklist: RTL text flow on the new longer scenes, scroll behavior on bottom text panels with long paragraphs, scene-dot indicator at 7, 9, and 10-scene stories, placeholder fallback when an image file is absent.

### Phase 8 — Report
`IMPLEMENTATION_REPORT.md` — written last, after all other phases are actually done and verified.

## Testing plan (detail)

1. `test/content/models/story_parsing_test.dart` — extend with cases for the new optional scene fields (present, absent, and mixed within one story).
2. `test/content/bundled_catalog_test.dart` — assertion counts updated to reflect the new readable-title count (7 titles / 9 editions after Phase 4).
3. `test/core/widgets/placeholder_art_test.dart` (new) — verifies fallback-to-gradient when `imagePath` is null or points at a non-existent asset, and that it does not throw.
4. Existing reader/story-card/library/recommendation tests are re-run as regression checks; none should need behavioral changes since all additions are additive.
