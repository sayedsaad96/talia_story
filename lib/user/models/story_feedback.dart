/// Simple parent feedback captured at end-of-story (`02_MVP_SCOPE.md` §4).
enum StoryFeedback {
  loved,
  okay,
  notForUs;

  static StoryFeedback? fromId(String? id) {
    switch (id) {
      case 'loved':
        return StoryFeedback.loved;
      case 'okay':
        return StoryFeedback.okay;
      case 'not_for_us':
        return StoryFeedback.notForUs;
      default:
        return null;
    }
  }

  String get id {
    switch (this) {
      case StoryFeedback.loved:
        return 'loved';
      case StoryFeedback.okay:
        return 'okay';
      case StoryFeedback.notForUs:
        return 'not_for_us';
    }
  }
}
