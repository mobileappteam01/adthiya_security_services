/// Central spacing scale (density-independent pixels).
///
/// Use these tokens for padding, margins, and gaps. Do not invent one-off
/// spacing values in feature UI.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double mdPlus = 20;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 40;

  /// Alias map for documentation / design reviews.
  static const Map<String, double> scale = <String, double>{
    '4': xxs,
    '8': xs,
    '12': sm,
    '16': md,
    '20': mdPlus,
    '24': lg,
    '32': xl,
    '40': xxl,
  };
}
