# Talia's Story — Product Requirements Document (PRD)

**Version:** 1.0  
**Status:** MVP Definition  
**Platforms:** Android first, iOS-ready  
**Framework:** Flutter  

## 1. Product summary

Talia's Story is a parent-child storytelling app for children aged 4–8. It offers original illustrated story series in Egyptian Arabic and simplified Modern Standard Arabic, plus selected dual-edition stories. The experience recreates the charm of classic children's magazines while remaining modern, calm, safe, and easy to use at bedtime.

## 2. Personas

### Persona A — Busy parent
Needs a story in under 20 seconds, without searching or evaluating content.

### Persona B — Story-loving parent
Enjoys acting, asking questions, and exploring recurring characters.

### Persona C — Child aged 4–5
Relies heavily on images, repetition, and short sessions.

### Persona D — Child aged 6–8
Can follow longer plots, mysteries, humor, and simple choices.

## 3. User stories

### Onboarding
- As a parent, I can select an age range so recommendations are appropriate.
- As a parent, I can select Egyptian Arabic, MSA, or both.
- As a parent, I can enter the app without creating an account.

### Discovery
- As a parent, I can immediately see a recommended story.
- As a parent, I can filter stories by language, age, duration, and series.
- As a child with parent guidance, I can recognize my favorite series by visual identity.

### Reading
- As a parent, I can read page-by-page with large, legible Arabic text.
- As a parent, I can hide controls to focus on illustration and text.
- As a parent, I can receive optional acting cues.
- As a parent, I can resume where we stopped.

### Completion
- As a parent, I can ask my child a discussion question.
- As a parent, I can favorite the story.
- As a parent, I can jump to another story from the same series.

## 4. Functional requirements

### FR-01 Onboarding
**Inputs:** age band, language preference.  
**Storage:** local settings.  
**Acceptance criteria:** onboarding can be completed in under 45 seconds; no required email.

### FR-02 Home recommendation
System displays one primary recommendation based on age, language preference, unread/unfinished state, and editorial priority.

### FR-03 Library filters
Filters can be combined and cleared. No-result state suggests removing filters.

### FR-04 Story metadata
Every story must contain:
- stable id
- slug
- title
- language mode
- age band
- estimated duration
- series
- cover asset
- description
- characters
- pages
- end question
- activity metadata (optional)
- premium/free status
- version

### FR-05 Story reader
- Supports portrait mobile layout.
- Supports RTL page/text flow.
- Keeps page position.
- Loads next page smoothly.
- Supports image + text composition variants.
- Supports optional SFX cue actions.
- Supports optional parent performance cue.

### FR-06 Favorites
Favorite/unfavorite persists locally.

### FR-07 Continue reading
Most recent unfinished stories appear on Home.

### FR-08 Reading history
Store completion date and repeat count locally.

### FR-09 Offline behavior
Bundled/free stories work without network. If downloadable premium content exists, download status is explicit and failures are recoverable.

### FR-10 Premium lock
Premium cards remain browsable but clearly marked. Paywall should explain value, not interrupt reading mid-story.

### FR-11 Parent gate
Any action involving purchases, external links, account management, or data export must sit behind a parent-oriented confirmation/gate.

## 5. Content requirements

### CR-01 Originality
No copyrighted Disney characters, names, recognizable derivative designs, or copied plots.

### CR-02 Language consistency
Each story is editorially tagged:
- `egyptian_arabic`
- `msa_simplified`
- `dual_edition`

### CR-03 Age suitability
Text length, vocabulary, plot complexity, and visual tension must comply with the selected age band.

### CR-04 Safety
No graphic violence, sexual content, hate content, dangerous imitation instructions, glamorized bullying, or manipulative monetization.

### CR-05 Moral framing
Stories may model values but should not feel like sermons. Plot and humor come first.

## 6. Non-functional requirements

### Performance
- Smooth 60fps target on mainstream Android devices where feasible.
- Reader page transition must not visibly jank due to image decoding.
- Preload adjacent story page assets.
- Use appropriately compressed images.

### Accessibility
- Dynamic text support where layout permits.
- High legibility Arabic font.
- Sufficient contrast.
- Avoid important information encoded only by color.
- Narration-ready semantics.

### Localization
- RTL-first architecture.
- No hard-coded UI strings.
- Arabic UI at MVP; architecture allows English UI later.

### Reliability
- Story progress should never be lost during normal app restarts.
- Content parser must fail gracefully and log invalid content metadata.

### Privacy
- Minimize child data.
- No child behavioral advertising.
- No unnecessary microphone/camera permission.

## 7. Information architecture

- Home
- Explore / Library
- Series
- Favorites
- Parent / Settings
- Story Details
- Reader
- Story Complete
- Premium / Subscription (if enabled)

## 8. Analytics events

- onboarding_started
- onboarding_completed
- language_preference_selected
- story_card_opened
- story_started
- story_page_viewed
- story_completed
- story_abandoned
- story_favorited
- discussion_question_viewed
- activity_started
- series_opened
- premium_paywall_viewed
- subscription_started

Do not send raw story-reading voice or child-generated personal data.

## 9. Recommendation logic v1

Use deterministic local logic:
1. Match age band.
2. Match preferred language.
3. Prefer unfinished story first if recent.
4. Otherwise prefer new/unread editorially featured content.
5. Avoid recommending the same completed story too frequently unless favorited.

No ML required in MVP.

## 10. Error states

- Story asset missing → show friendly retry/fallback, never blank reader.
- Content metadata invalid → hide broken story from library and log issue.
- Download interrupted → allow resume/retry.
- Purchase state unknown → do not revoke previously verified local access until revalidated.

## 11. Definition of done

A feature is done when:
- Functional acceptance criteria pass.
- Arabic RTL is tested on small/medium/large phone widths.
- Empty/loading/error states exist.
- Analytics event is implemented where specified.
- Accessibility labels exist for interactive controls.
- Tests cover core domain logic.
