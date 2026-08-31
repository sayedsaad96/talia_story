import 'package:talia_story/content/models/age_band.dart';
import 'package:talia_story/content/models/story.dart';
import 'package:talia_story/content/models/story_language.dart';
import 'package:talia_story/content/models/story_page.dart';
import 'package:talia_story/content/models/page_layout_type.dart';

/// Test-only builder for a minimally valid, readable [Story].
Story buildStory({
  required String id,
  String seriesId = 'haret_al_hakayat',
  StoryLanguage language = StoryLanguage.egyptianArabic,
  AgeBand ageBand = AgeBand.age6to7,
  int minutes = 7,
  bool comingSoon = false,
  String? storyGroupId,
  List<String> characterIds = const [],
}) {
  return Story(
    id: id,
    slug: id,
    title: 'Story $id',
    language: language,
    ageBand: ageBand,
    estimatedDuration: Duration(minutes: minutes),
    seriesId: seriesId,
    coverAsset: 'cover_$id',
    description: 'Description for $id',
    characterIds: characterIds,
    pages: comingSoon
        ? const []
        : [
            StoryPage(
              id: '${id}_p1',
              imageAsset: '${id}_p1_art',
              text: 'Once upon a time...',
              layout: PageLayoutType.fullIllustrationText,
            ),
          ],
    endQuestion: 'What did you think?',
    storyGroupId: storyGroupId,
  );
}
