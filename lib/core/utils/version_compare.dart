/// Semantic version comparison helpers for app-update checks.
abstract final class VersionCompare {
  /// Returns a negative number if [a] < [b], zero if equal, positive if [a] > [b].
  ///
  /// Compares numeric segments left-to-right (e.g. `1.2.0` vs `1.10.0`).
  /// Non-numeric suffixes on a segment are ignored after the integer part.
  static int compare(String a, String b) {
    final left = _segments(a);
    final right = _segments(b);
    final length = left.length > right.length ? left.length : right.length;

    for (var i = 0; i < length; i++) {
      final l = i < left.length ? left[i] : 0;
      final r = i < right.length ? right[i] : 0;
      if (l != r) {
        return l.compareTo(r);
      }
    }
    return 0;
  }

  /// Whether [current] is strictly older than [latest].
  static bool isOlderThan(String current, String latest) =>
      compare(current, latest) < 0;

  static List<int> _segments(String version) {
    final cleaned = version.trim();
    if (cleaned.isEmpty) {
      return const [0];
    }
    return cleaned.split('.').map((part) {
      final match = RegExp(r'^(\d+)').firstMatch(part.trim());
      if (match == null) {
        return 0;
      }
      return int.tryParse(match.group(1)!) ?? 0;
    }).toList();
  }
}
