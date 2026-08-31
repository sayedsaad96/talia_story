import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talia_story/core/utils/image_asset_resolver.dart';
import 'package:talia_story/core/widgets/placeholder_art.dart';

void main() {
  group('ImageAssetResolver', () {
    test('resolves asset keys to assets/images/stories/<key>.webp', () {
      expect(
        ImageAssetResolver.resolve('cover_story_001'),
        'assets/images/stories/cover_story_001.webp',
      );
      expect(
        ImageAssetResolver.resolve('story_001_tree_mark'),
        'assets/images/stories/story_001_tree_mark.webp',
      );
    });
  });

  group('PlaceholderArt Widget', () {
    testWidgets('renders gradient placeholder when imagePath is null without error', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 200,
              child: PlaceholderArt(
                seedKey: 'cover_story_001',
                accentColor: Colors.orange,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(PlaceholderArt), findsOneWidget);
      expect(find.byIcon(Icons.auto_stories_rounded), findsWidgets);
    });

    testWidgets('renders gracefully when imagePath is not in bundle (fallback triggers)', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 200,
              child: PlaceholderArt(
                seedKey: 'story_999_nonexistent',
                imagePath: 'assets/images/stories/nonexistent_image.webp',
                accentColor: Colors.teal,
                altText: 'وصف بديل تجريبي',
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.byType(PlaceholderArt), findsOneWidget);
      expect(find.bySemanticsLabel('وصف بديل تجريبي'), findsOneWidget);
    });
  });
}
