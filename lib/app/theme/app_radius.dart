import 'package:flutter/painting.dart';

/// Central corner-radius tokens.
abstract final class AppRadius {
  static const double none = 0;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double full = 999;

  static const BorderRadiusGeometry xsAll = BorderRadius.all(
    Radius.circular(xs),
  );
  static const BorderRadiusGeometry smAll = BorderRadius.all(
    Radius.circular(sm),
  );
  static const BorderRadiusGeometry mdAll = BorderRadius.all(
    Radius.circular(md),
  );
  static const BorderRadiusGeometry lgAll = BorderRadius.all(
    Radius.circular(lg),
  );
  static const BorderRadiusGeometry xlAll = BorderRadius.all(
    Radius.circular(xl),
  );
}
