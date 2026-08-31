# Talia's Story — UX/UI Brief

## 1. UX goal

A parent should be able to go from app launch to reading a good story in **under 20 seconds**.

The interface should feel calmer than video platforms and richer than a plain ebook library.

## 2. Design principles

1. Story first.
2. Large tap targets.
3. Strong RTL support.
4. Minimal bedtime stimulation.
5. Characters drive navigation more than abstract categories.
6. Language is always visible and never ambiguous.
7. Parents control purchases/settings.
8. No infinite-scroll addiction patterns.

## 3. Navigation

Recommended bottom navigation:
- **الرئيسية**
- **استكشف**
- **السلاسل**
- **المفضلة**
- **للأهل**

For very lean MVP, combine `السلاسل` into `استكشف` and use 4 tabs.

## 4. Onboarding flow

### Screen 1 — Welcome
Hero illustration with parent + child reading.
Copy: `كل ليلة… حكاية تقرّبكم من بعض.`
CTA: `نبدأ`

### Screen 2 — Child age
Options:
- 4–5
- 6–7
- 8+

### Screen 3 — Story language
Cards:
- 🇪🇬 `عامية مصرية`
- 📖 `عربية فصحى`
- `الاتنين`

Explain simply:
- `قصص بتحسّها زي الحكاية في البيت.`
- `قصص بفصحى سهلة ومناسبة للأطفال.`

### Screen 4 — Ready
Suggested first story + `ابدأ أول حكاية`.

## 5. Home screen

Order:
1. Greeting/daypart.
2. Hero: `حكاية النهارده`.
3. Continue reading (only when relevant).
4. Language quick chips.
5. Featured series carousel.
6. `قصص قصيرة قبل النوم`.
7. `العدد الجديد` magazine-style collection.

Avoid more than 5–6 visible modules.

## 6. Story card anatomy

Must include:
- Cover/character art.
- Title.
- Duration.
- Age tag optionally.
- Language badge:
  - `عامية مصرية`
  - `فصحى`
  - `نسختين`
- Premium lock if applicable.

## 7. Library / Explore

Top search is optional in MVP due to small catalog. Prioritize visual filters:
- اللغة
- السن
- المدة
- السلسلة

Use bottom sheet filters on mobile.

## 8. Series page

Hero visual with characters + one-sentence promise.
Examples:
- `حكايات الحارة — كل يوم فيه مغامرة صغيرة.`
- `نادي المستكشفين — كل لغز وراه حكاية.`

Then story list ordered editorially, not purely chronologically.

## 9. Story details screen

Above fold:
- Large cover.
- Title.
- series.
- language badge.
- duration.
- age.
- CTA `ابدأ الحكاية`.

Below:
- Short description.
- character chips.
- optional language switch for dual editions.
- favorite/download.

## 10. Reader UX

### Reader modes
MVP core: **أنا أحكي**.
Future: `احكيلي` narrated mode.

### Layout
Support several page templates:
1. Full illustration + text panel.
2. Top illustration / bottom text.
3. Text over safe-area illustration.
4. Comic-like two-scene page sparingly.

### Controls
Tap page to reveal:
- Back.
- page progress.
- text size.
- optional sound toggle.
- exit.

### Parent cue
Small unobtrusive chip near text, e.g. `بهمس`.

### Page gesture
Primary: horizontal swipe / tap navigation consistent with RTL expectations. Test carefully with Flutter page controller so movement feels natural to Arabic readers.

## 11. End-of-story screen

Visual celebration should be warm, not casino-like.

Show:
- `خلصت الحكاية ❤️`
- Discussion question.
- Optional activity.
- `حبوها؟` simple feedback.
- `حكاية تانية من نفس السلسلة`.

## 12. Parent area

- Child age preference.
- story language preference.
- downloaded stories.
- subscription.
- restore purchases.
- privacy.
- content/about.
- app language (future).

No detailed child scoring in MVP.

## 13. Visual design direction

### Mood
Premium children's editorial illustration + modern mobile clarity.

### Avoid
- Generic gradient-heavy AI-app look.
- Over-rounded everything.
- Excessive glassmorphism.
- Neon colors.
- Tiny decorative Arabic fonts.
- UI that resembles Netflix/YouTube Kids too closely.

### Typography
Use a highly legible Arabic typeface for reading text and a more expressive but still readable display face for covers/headings. Reading typography must win over branding.

### Color system
Create a warm core brand palette and allow each series one accent family. Do not let every story invent a completely new UI palette.

## 14. Responsive/adaptive requirements

Test at minimum:
- 320–360dp narrow Android.
- 390–430dp modern phones.
- tablets in portrait.

Reader must respect safe areas, large text, and landscape fallback, though portrait is primary.

## 15. UX acceptance tests

- New parent starts a free story in <=20 seconds after onboarding.
- Parent can identify story language from every card/details page.
- Child cannot accidentally purchase from reader.
- Reader text remains readable on narrow Android devices.
- Switching dual edition preserves story page index where practical.
- Back navigation never loses reading progress.
