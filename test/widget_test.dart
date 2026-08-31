import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talia_story/app/localization/app_localizations.dart';
import 'package:talia_story/features/onboarding/presentation/onboarding_screen.dart';
import 'package:talia_story/user/repositories/user_state_repository.dart';

class _MockUserStateRepository extends Mock implements UserStateRepository {}

void main() {
  testWidgets('onboarding shows the welcome step first', (tester) async {
    final repository = _MockUserStateRepository();

    await tester.pumpWidget(
      RepositoryProvider<UserStateRepository>.value(
        value: repository,
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            ...AppLocalizations.localizationsDelegates,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const OnboardingScreen(),
        ),
      ),
    );

    expect(find.text('كل ليلة… حكاية تقرّبكم من بعض.'), findsOneWidget);
    expect(find.text('نبدأ'), findsOneWidget);
  });
}
