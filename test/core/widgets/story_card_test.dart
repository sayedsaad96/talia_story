import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talia_story/app/localization/app_localizations.dart';
import 'package:talia_story/core/widgets/story_card.dart';

import '../../helpers/sample_content.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        ...AppLocalizations.localizationsDelegates,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(body: child),
    );
  }

  testWidgets('shows title, duration and a coming-soon badge when unreadable', (tester) async {
    final story = buildStory(id: 'story_004', comingSoon: true, minutes: 4);

    await tester.pumpWidget(
      wrap(
        StoryCard(
          story: story,
          series: null,
          isFavorite: false,
          onTap: () {},
        ),
      ),
    );

    expect(find.text(story.title), findsOneWidget);
    expect(find.text('4 د'), findsOneWidget);
    expect(find.text('قريباً'), findsOneWidget);
  });

  testWidgets('tapping the card triggers onTap', (tester) async {
    final story = buildStory(id: 'story_001');
    var tapped = false;

    await tester.pumpWidget(
      wrap(
        StoryCard(
          story: story,
          series: null,
          isFavorite: false,
          onTap: () => tapped = true,
        ),
      ),
    );

    await tester.tap(find.byType(StoryCard));
    expect(tapped, isTrue);
  });
}
