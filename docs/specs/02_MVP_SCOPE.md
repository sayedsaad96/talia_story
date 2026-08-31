# Talia's Story — MVP Scope

## 1. MVP goal

Validate whether parents with children aged 4–8 repeatedly use Talia's Story as a family storytelling ritual.

The MVP must prove **retention and story attachment**, not technological complexity.

## 2. MVP product constraints

- Mobile-first Flutter app.
- Android first; architecture remains iOS-ready.
- Arabic RTL first.
- Local-first content delivery where practical.
- No mandatory account for first launch unless needed for purchases.
- No open child profiles with personally identifying data.
- No user-generated public content.
- No unrestricted AI story generation.
- No social feed.
- No chat.

## 3. Launch content

### Story inventory
- 30 original stories.
- 12 Egyptian Arabic.
- 12 simplified MSA.
- 6 dual-edition stories.

### Length
- Short: 3–5 minutes.
- Standard: 6–8 minutes.
- Long: 9–12 minutes.

### Age tags
- 4–5.
- 6–7.
- 8+.

### Core series
1. **حكايات الحارة** — daily Egyptian family comedy/adventure.
2. **نادي المستكشفين** — mystery, science, discovery.
3. **فلفل ومصايبه** — short comedic stories.
4. **حكايات تيتا نوال** — warm folklore-inspired MSA tales.

## 4. Must-have features

### Onboarding
- Parent-facing intro.
- Select child age band.
- Select preferred story language(s): Egyptian Arabic / MSA / both.
- Skip account creation.

### Home
- Story of the day.
- Continue reading.
- Language sections.
- Featured series.
- New issue/collection.
- Favorites shortcut.

### Library
- Filter by language.
- Filter by age.
- Filter by duration.
- Filter by series/theme.
- Story cards with clear language badges.

### Story details
- Cover.
- Title.
- Language.
- age band.
- duration.
- short description.
- characters.
- start reading.
- favorite.
- offline state when supported.

### Reading mode
- Page-by-page illustrated story.
- RTL navigation suitable for Arabic expectations.
- Tap to show/hide reading controls.
- Progress indicator.
- Optional sound-effect triggers defined by content metadata.
- Parent performance cues such as: “بهمس”، “بحماس”، “استنى رد الطفل”.
- Resume from last page.
- Prevent accidental screen sleep during active reading.

### End-of-story
- One discussion question.
- Optional small activity/puzzle.
- Favorite button.
- Replay / related story.
- Simple parent feedback: loved it / okay / not for us.

### Local library state
- Reading history.
- Favorites.
- progress.
- downloaded story metadata.
- preferences.

## 5. Nice-to-have if time permits

- Pre-recorded narration for a small subset.
- Ambient soundscape.
- Issue cover animation.
- Parent “reading streak” without child-pressure gamification.
- Shareable story cover card (not story pages/copyrighted content).

## 6. Explicitly out of MVP

- AI custom story generation.
- Child avatar insertion.
- Voice cloning.
- Parent voice recording library.
- Social/community features.
- Comments.
- School dashboards.
- Teacher accounts.
- Complex gamification economy.
- In-story branching with many paths.
- Character merchandise store.
- Live backend CMS unless content operations prove it is necessary.

## 7. MVP success criteria

After closed beta / initial launch, look for:
- At least 35–40% of activated families completing a second story within 7 days.
- Strong completion (>70%) on standard-length stories.
- Evidence that at least one recurring character/series is requested repeatedly.
- Parents clearly understanding language choice without explanation.
- Story session rating skewing positive.
- At least 20% of retained users using both Egyptian Arabic and MSA content over time.

These are hypotheses, not guaranteed benchmarks; adjust after real usage.

## 8. Release gate

Do not launch publicly until:
- All 30 stories have editorial review.
- Every story is checked for age suitability and linguistic consistency.
- Illustrations pass character consistency review.
- No broken RTL layout on target Android sizes.
- App works fully through the first free story without account creation.
- Offline/poor-network behavior is graceful.
- Purchases, if enabled, have restore/recovery flows.
