/// Thrown when a raw content JSON payload cannot be parsed into a domain
/// model because required fields are missing or malformed.
class ContentParseException implements Exception {
  ContentParseException(this.sourceId, this.message);

  final String sourceId;
  final String message;

  @override
  String toString() => 'ContentParseException($sourceId): $message';
}

/// Thrown when parsed content fails cross-referential validation, e.g.
/// duplicate ids, dangling series/character references, or broken
/// dual-edition links. Collected in [ContentValidationReport] rather than
/// thrown for every single issue.
class ContentValidationException implements Exception {
  ContentValidationException(this.issues);

  final List<String> issues;

  @override
  String toString() => 'ContentValidationException:\n${issues.join('\n')}';
}
