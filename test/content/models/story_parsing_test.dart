import 'package:flutter_test/flutter_test.dart';
import 'package:talia_story/content/models/age_band.dart';
import 'package:talia_story/content/models/story.dart';
import 'package:talia_story/content/models/story_group.dart';
import 'package:talia_story/content/models/story_language.dart';

void main() {
  group('Story.fromJson', () {
    test('parses a fully specified story', () {
      final story = Story.fromJson({
        'id': 'story_001',
        'slug': 'sirr_al_shagara',
        'title': 'سر الشجرة الكبيرة',
        'series': 'haret_al_hakayat',
        'language_mode': 'egyptian_arabic',
        'age_band': '6_7',
        'estimated_minutes': 7,
        'end_question': 'لو كنت مكان ليلى؟',
        'characters': ['laila', 'salim'],
        'pages': [
          {
            'id': 'story_001_p1',
            'image_asset': 'art_1',
            'text': 'كان يا ما كان',
            'layout': 'full_illustration_text',
          },
        ],
      });

      expect(story.id, 'story_001');
      expect(story.language, StoryLanguage.egyptianArabic);
      expect(story.ageBand, AgeBand.age6to7);
      expect(story.estimatedDuration, const Duration(minutes: 7));
      expect(story.pages, hasLength(1));
      expect(story.isComingSoon, isFalse);
    });

    test('parses story pages with new scene fields (scene_title, image_prompt, alt_text, mood_hint)', () {
      final story = Story.fromJson({
        'id': 'story_001',
        'slug': 'sirr_al_shagara',
        'title': 'سر الشجرة الكبيرة',
        'series': 'haret_al_hakayat',
        'language_mode': 'egyptian_arabic',
        'age_band': '6_7',
        'estimated_minutes': 7,
        'end_question': 'لو كنت مكان ليلى؟',
        'characters': ['laila', 'salim'],
        'pages': [
          {
            'id': 'story_001_p1',
            'image_asset': 'story_001_tree_mark',
            'text': 'كان يا ما كان في قديم الزمان',
            'layout': 'full_illustration_text',
            'scene_title': 'علامة الصباح الغامضة',
            'image_prompt': 'Warm, colorful storybook illustration...',
            'alt_text': 'ليلى تلمس علامة النجمة',
            'mood_hint': 'غموض لطيف',
            'parent_cue': {'text': '🎭 قلها بصوت مشوق'},
          },
        ],
      });

      final page = story.pages.first;
      expect(page.id, 'story_001_p1');
      expect(page.imageAsset, 'story_001_tree_mark');
      expect(page.sceneTitle, 'علامة الصباح الغامضة');
      expect(page.imagePrompt, 'Warm, colorful storybook illustration...');
      expect(page.altText, 'ليلى تلمس علامة النجمة');
      expect(page.moodHint, 'غموض لطيف');
      expect(page.parentCue?.text, '🎭 قلها بصوت مشوق');
    });

    test('treats a story with no pages as coming-soon', () {
      final story = Story.fromJson({
        'id': 'story_004',
        'slug': 'meen_akal_alkahka',
        'title': 'مين أكل الكحكة؟',
        'series': 'felfel_wa_masayebih',
        'language_mode': 'egyptian_arabic',
        'age_band': '4_5',
        'estimated_minutes': 4,
        'end_question': '؟',
      });

      expect(story.isComingSoon, isTrue);
    });

    test('throws when a required field is missing', () {
      expect(
        () => Story.fromJson({
          'id': 'story_broken',
          'slug': 'broken',
          // title is missing
          'series': 'haret_al_hakayat',
          'language_mode': 'egyptian_arabic',
          'age_band': '6_7',
          'estimated_minutes': 5,
          'end_question': '؟',
        }),
        throwsArgumentError,
      );
    });

    test('throws on an unknown language_mode', () {
      expect(
        () => Story.fromJson({
          'id': 'story_broken',
          'slug': 'broken',
          'title': 'title',
          'series': 'haret_al_hakayat',
          'language_mode': 'klingon',
          'age_band': '6_7',
          'estimated_minutes': 5,
          'end_question': '؟',
        }),
        throwsArgumentError,
      );
    });
  });

  group('StoryGroup.fromJson', () {
    test('parses a valid dual-edition group', () {
      final group = StoryGroup.fromJson({
        'story_group_id': 'group_025',
        'editions': [
          {'story_id': 'story_025_egy', 'language': 'egyptian_arabic'},
          {'story_id': 'story_025_msa', 'language': 'msa_simplified'},
        ],
      });

      expect(group.egyptianArabicStoryId, 'story_025_egy');
      expect(group.msaStoryId, 'story_025_msa');
    });

    test('throws when an edition language is missing', () {
      expect(
        () => StoryGroup.fromJson({
          'story_group_id': 'group_025',
          'editions': [
            {'story_id': 'story_025_egy', 'language': 'egyptian_arabic'},
            {'story_id': 'story_025_egy_again', 'language': 'egyptian_arabic'},
          ],
        }),
        throwsArgumentError,
      );
    });
  });
}
