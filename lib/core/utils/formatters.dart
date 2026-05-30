/// Formatting helpers kept pure (no Flutter imports) so they are trivial to
/// unit-test.
class Formatters {
  const Formatters._();

  /// Formats a [Duration] as `m:ss` or `h:mm:ss` for the progress bar labels.
  ///
  /// ```dart
  /// Formatters.duration(Duration(seconds: 65));   // "1:05"
  /// Formatters.duration(Duration(hours: 1, minutes: 2, seconds: 3)); // "1:02:03"
  /// ```
  static String duration(Duration d) {
    if (d.isNegative) d = Duration.zero;
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    final seconds = d.inSeconds.remainder(60);

    final ss = seconds.toString().padLeft(2, '0');
    if (hours > 0) {
      final mm = minutes.toString().padLeft(2, '0');
      return '$hours:$mm:$ss';
    }
    return '$minutes:$ss';
  }
}
