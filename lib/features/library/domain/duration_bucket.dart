/// Duration filter buckets (`02_MVP_SCOPE.md` §3 "Length").
enum DurationBucket {
  short, // 3-5 minutes
  standard, // 6-8 minutes
  long; // 9-12 minutes

  bool matches(Duration duration) {
    final minutes = duration.inMinutes;
    switch (this) {
      case DurationBucket.short:
        return minutes <= 5;
      case DurationBucket.standard:
        return minutes >= 6 && minutes <= 8;
      case DurationBucket.long:
        return minutes >= 9;
    }
  }
}
