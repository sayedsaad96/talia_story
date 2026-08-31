import '../../core/logging/app_logger.dart';
import '../models/character.dart';
import '../models/content_bundle.dart';
import '../models/series.dart';
import '../models/story.dart';
import '../models/story_group.dart';
import '../parser/content_loader.dart';
import '../validators/content_validator.dart';

/// Single source of truth for the parsed & validated content catalog.
///
/// Loads once, caches in memory for the app session
/// (`08_TECHNICAL_ARCHITECTURE.md` §7/§8: "cache parsed story models").
class ContentRepository {
  ContentRepository({
    required this._loader,
    this._validator = const ContentValidator(),
  });

  final ContentLoader _loader;
  final ContentValidator _validator;

  ContentBundle? _cache;

  Future<ContentBundle> loadCatalog() async {
    final cached = _cache;
    if (cached != null) return cached;

    final result = await _loader.load();
    for (final error in result.parseErrors) {
      AppLogger.warning('Content parse issue: $error');
    }

    final report = _validator.validate(result.bundle);
    for (final issue in report.issues) {
      AppLogger.warning('Content validation issue: $issue');
    }

    _cache = result.bundle;
    return result.bundle;
  }

  Future<List<Story>> getAllStories() async => (await loadCatalog()).stories;

  Future<Story?> getStoryById(String id) async {
    final stories = await getAllStories();
    for (final story in stories) {
      if (story.id == id) return story;
    }
    return null;
  }

  Future<List<Series>> getAllSeries() async => (await loadCatalog()).series;

  Future<Series?> getSeriesById(String id) async {
    final all = await getAllSeries();
    for (final s in all) {
      if (s.id == id) return s;
    }
    return null;
  }

  Future<List<Character>> getCharactersByIds(List<String> ids) async {
    final all = (await loadCatalog()).characters;
    return all.where((c) => ids.contains(c.id)).toList();
  }

  Future<List<Story>> getStoriesBySeries(String seriesId) async {
    final all = await getAllStories();
    return all.where((s) => s.seriesId == seriesId).toList();
  }

  Future<StoryGroup?> getGroupForStory(String storyId) async {
    final groups = (await loadCatalog()).storyGroups;
    for (final g in groups) {
      if (g.egyptianArabicStoryId == storyId || g.msaStoryId == storyId) {
        return g;
      }
    }
    return null;
  }
}
