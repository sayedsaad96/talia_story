# Asset Naming Guide — Talia's Story

This guide establishes the visual asset organization, file naming standards, dimensions, and integration pipeline for all generated illustrations across **Talia’s Story**.

---

## 1. Directory Structure

All generated artwork lives in a flat directory under `assets/images/stories/`:

```
assets/
 ├─ content/
 │   ├─ characters.json
 │   ├─ series.json
 │   ├─ story_groups.json
 │   ├─ stories_index.json
 │   └─ stories/
 │       ├─ story_001.json
 │       ├─ ...
 └─ images/
     ├─ manifest.json                    <-- Machine-readable asset tracker
     └─ stories/
         ├─ cover_story_001.webp         <-- Story cover illustration
         ├─ story_001_tree_mark.webp     <-- Scene 1 illustration
         ├─ story_001_laila_salim.webp   <-- Scene 2 illustration
         └─ ...
```

---

## 2. Naming Conventions

All image asset filenames must use **lowercase ASCII with underscores** and `.webp` extension.

### Story Covers
* Pattern: `cover_story_<id>.webp`
* Examples:
  * `cover_story_001.webp`
  * `cover_story_013.webp`
  * `cover_story_025_egy.webp`

### Story Scenes
* Pattern: `story_<id>_<semantic_key>.webp`
* Examples:
  * `story_001_tree_mark.webp` (Scene 1 of story 001)
  * `story_001_digging_root.webp` (Scene 4 of story 001)
  * `story_013_boat_moonlight.webp` (Scene 1 of story 013)
  * `story_015_bee_lost_flower.webp` (Scene 1 of story 015)
  * `story_025_egy_attic_door.webp` (Scene 1 of story 025 EGY)

> **Key Rule:** The asset key stored in `Story.coverAsset` and `StoryPage.imageAsset` matches the filename stem exactly. `ImageAssetResolver.resolve(key)` directly appends `assets/images/stories/<key>.webp`.

---

## 3. Image Specifications

| Property | Standard / Recommendation |
|---|---|
| **Format** | `WEBP` (preferred for high quality and small package size) or `PNG` |
| **Color Space** | sRGB |
| **Scene Aspect Ratio** | 4:3 (e.g., 1600 × 1200 px) or 16:9 for full-bleed spreads |
| **Cover Aspect Ratio** | 1:1 square (e.g., 1024 × 1024 px) or 4:3 |
| **Max File Size** | < 250 KB per scene image after WebP compression |
| **Safe Zone** | Keep focal subjects and character faces centered within the 80% inner box to prevent clipping during responsive scaling. |

---

## 4. Fallback Architecture

To ensure the app never crashes or displays a blank screen when an asset is not yet generated:
1. `ImageAssetResolver` formats the asset path (`assets/images/stories/<key>.webp`).
2. `PlaceholderArt` attempts to load `Image.asset(imagePath)`.
3. If the asset does not exist in the bundle or fails to load, `errorBuilder` silently falls back to a beautiful, deterministic gradient card themed with the story's series accent color and an icon.

---

## 5. Asset Manifest (`assets/images/manifest.json`)

The manifest tracks every required asset across all stories, including its prompt, target path, and generation status (`pending` or `ready`). When an external generation run completes, new files can simply be dropped into `assets/images/stories/` and their status updated in the manifest.
