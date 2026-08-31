import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talia_story/content/parser/content_loader.dart';
import 'package:talia_story/content/validators/content_validator.dart';

/// Integration-style check that the real bundled content pack under
/// `assets/content/` parses cleanly and passes cross-referential
/// validation, per `08_TECHNICAL_ARCHITECTURE.md` §7: "A broken story
/// should fail tests/CI before release."
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled catalog has no parse errors and no validation issues', () async {
    final loader = ContentLoader(rootBundle);
    final result = await loader.load();

    expect(result.parseErrors, isEmpty, reason: result.parseErrors.join('\n'));

    final report = const ContentValidator().validate(result.bundle);
    expect(report.issues, isEmpty, reason: report.issues.join('\n'));
  });

  test('bundled catalog has exactly 30 launch titles across 36 editions', () async {
    final loader = ContentLoader(rootBundle);
    final result = await loader.load();

    expect(result.bundle.stories, hasLength(36));
    expect(result.bundle.storyGroups, hasLength(6));
    expect(result.bundle.series, hasLength(4));

    final readable = result.bundle.stories.where((s) => !s.isComingSoon);
    expect(readable, hasLength(9));
  });
}
