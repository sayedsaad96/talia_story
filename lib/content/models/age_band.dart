/// Editorial age bands as defined in `05_CONTENT_AND_LANGUAGE_GUIDE.md`.
enum AgeBand {
  age4to5,
  age6to7,
  age8plus;

  static AgeBand fromId(String id) {
    switch (id) {
      case '4_5':
        return AgeBand.age4to5;
      case '6_7':
        return AgeBand.age6to7;
      case '8_plus':
      case '8+':
        return AgeBand.age8plus;
      default:
        throw ArgumentError('Unknown age band id: $id');
    }
  }

  String get id {
    switch (this) {
      case AgeBand.age4to5:
        return '4_5';
      case AgeBand.age6to7:
        return '6_7';
      case AgeBand.age8plus:
        return '8_plus';
    }
  }
}
