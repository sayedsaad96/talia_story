import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

import '../../core/errors/content_exceptions.dart';
import '../models/character.dart';
import '../models/content_bundle.dart';
import '../models/series.dart';
import '../models/story.dart';
import '../models/story_group.dart';

/// Reads the bundled JSON content pack from [AssetBundle] and parses it into
/// domain models. Any malformed record is skipped and reported through
/// [ContentLoadResult.parseErrors] rather than crashing the whole catalog
/// load (`08_TECHNICAL_ARCHITECTURE.md` §7, PRD §10 "content metadata invalid").
class ContentLoader {
  const ContentLoader(this._assetBundle, {this.basePath = 'assets/content'});

  final AssetBundle _assetBundle;
  final String basePath;

  Future<ContentLoadResult> load() async {
    final parseErrors = <String>[];

    final series = await _loadList(
      '$basePath/series.json',
      'series',
      (json) => Series.fromJson(json),
      parseErrors,
    );
    final characters = await _loadList(
      '$basePath/characters.json',
      'characters',
      (json) => Character.fromJson(json),
      parseErrors,
    );
    final storyGroups = await _loadList(
      '$basePath/story_groups.json',
      'story_groups',
      (json) => StoryGroup.fromJson(json),
      parseErrors,
    );

    final stories = await _loadStories(parseErrors);

    return ContentLoadResult(
      bundle: ContentBundle(
        stories: stories,
        series: series,
        characters: characters,
        storyGroups: storyGroups,
      ),
      parseErrors: parseErrors,
    );
  }

  Future<List<Story>> _loadStories(List<String> parseErrors) async {
    Map<String, dynamic> index;
    try {
      final raw = await _assetBundle.loadString('$basePath/stories_index.json');
      index = jsonDecode(raw) as Map<String, dynamic>;
    } catch (e) {
      parseErrors.add('stories_index.json: failed to load ($e)');
      return const [];
    }

    final ids = (index['stories'] as List?)?.cast<String>() ?? const [];
    final stories = <Story>[];
    for (final id in ids) {
      final path = '$basePath/stories/$id.json';
      try {
        final raw = await _assetBundle.loadString(path);
        final json = jsonDecode(raw) as Map<String, dynamic>;
        stories.add(Story.fromJson(json));
      } catch (e) {
        parseErrors.add('$path: $e');
      }
    }
    return stories;
  }

  Future<List<T>> _loadList<T>(
    String path,
    String listKey,
    T Function(Map<String, dynamic>) fromJson,
    List<String> parseErrors,
  ) async {
    Map<String, dynamic> decoded;
    try {
      final raw = await _assetBundle.loadString(path);
      decoded = jsonDecode(raw) as Map<String, dynamic>;
    } catch (e) {
      parseErrors.add('$path: failed to load ($e)');
      return const [];
    }

    final rawList = (decoded[listKey] as List?) ?? const [];
    final result = <T>[];
    for (var i = 0; i < rawList.length; i++) {
      try {
        result.add(fromJson(rawList[i] as Map<String, dynamic>));
      } catch (e) {
        parseErrors.add('$path[$i]: $e');
      }
    }
    return result;
  }
}

class ContentLoadResult {
  const ContentLoadResult({required this.bundle, required this.parseErrors});

  final ContentBundle bundle;
  final List<String> parseErrors;

  bool get hasParseErrors => parseErrors.isNotEmpty;

  void throwIfCritical(String sourceId) {
    if (hasParseErrors) {
      throw ContentParseException(sourceId, parseErrors.join('; '));
    }
  }
}
