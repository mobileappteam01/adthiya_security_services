/// Converts between API decimal hours and UI duration parts (hours + minutes).
///
/// Examples:
/// - `0.5`  ↔  0h 30m
/// - `1.25` ↔  1h 15m
/// - `2.75` ↔  2h 45m
abstract final class DecimalHoursDuration {
  /// Splits decimal hours into whole hours and remaining minutes (0–59).
  static (int hours, int minutes) toParts(double decimalHours) {
    final clamped = decimalHours < 0 ? 0.0 : decimalHours;
    final totalMinutes = (clamped * 60).round();
    return (totalMinutes ~/ 60, totalMinutes % 60);
  }

  /// Combines hours and minutes into decimal hours.
  ///
  /// Returns `null` when [minutes] is outside `0–59` or [hours] is negative.
  static double? tryFromParts({
    required int hours,
    required int minutes,
  }) {
    if (hours < 0 || minutes < 0 || minutes > 59) {
      return null;
    }
    return hours + (minutes / 60.0);
  }

  /// Parses Hours / Minutes text fields into decimal hours.
  ///
  /// Empty fields are treated as `0`. Returns `null` when either field is
  /// non-numeric or minutes are outside `0–59`.
  static double? tryFromFieldTexts({
    required String hoursText,
    required String minutesText,
  }) {
    final hours = _parseNonNegativeInt(hoursText, emptyAsZero: true);
    final minutes = _parseNonNegativeInt(minutesText, emptyAsZero: true);
    if (hours == null || minutes == null) {
      return null;
    }
    return tryFromParts(hours: hours, minutes: minutes);
  }

  static int? _parseNonNegativeInt(
    String raw, {
    required bool emptyAsZero,
  }) {
    final text = raw.trim();
    if (text.isEmpty) {
      return emptyAsZero ? 0 : null;
    }
    final value = int.tryParse(text);
    if (value == null || value < 0) {
      return null;
    }
    return value;
  }
}
