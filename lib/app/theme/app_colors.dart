import 'package:flutter/material.dart';

/// Canonical color tokens for Adithya Security Services.
///
/// Features must consume colors via [ThemeData.colorScheme] or
/// [AppSemanticColors.of], never by hard-coding [Color] literals.
abstract final class AppColors {
  // --- Brand / primary (#FFCC00) ---
  static const Color primary = Color(0xFFFFCC00);
  static const Color onPrimary = Color(0xFF1A1A1A);
  static const Color primaryContainer = Color(0xFFFEF3C7);
  static const Color onPrimaryContainer = Color(0xFF3D2E00);

  // --- Brand / secondary (#FEF3C7) ---
  static const Color secondary = Color(0xFFFEF3C7);
  static const Color onSecondary = Color(0xFF3D2E00);
  static const Color secondaryContainer = Color(0xFFFFF8E1);
  static const Color onSecondaryContainer = Color(0xFF3D2E00);

  // --- Tertiary ---
  static const Color tertiary = Color(0xFF5C5C5C);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFE8E8E8);
  static const Color onTertiaryContainer = Color(0xFF1A1A1A);

  // --- Neutrals / surfaces (light) ---
  static const Color background = Color(0xFFFAFAFA);
  static const Color onBackground = Color(0xFF1A1A1A);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF1A1A1A);
  static const Color surfaceVariant = Color(0xFFF3F3F3);
  static const Color onSurfaceVariant = Color(0xFF5C5C5C);
  static const Color outline = Color(0xFFD0D0D0);
  static const Color outlineVariant = Color(0xFFE8E8E8);
  static const Color shadow = Color(0xFF000000);
  static const Color scrim = Color(0xFF000000);
  static const Color inverseSurface = Color(0xFF2C2C2C);
  static const Color onInverseSurface = Color(0xFFF5F5F5);
  static const Color inversePrimary = Color(0xFFE6B800);

  // --- Dark brand containers ---
  static const Color primaryContainerDark = Color(0xFF5C4A00);
  static const Color onPrimaryContainerDark = Color(0xFFFEF3C7);
  static const Color secondaryDark = Color(0xFF4A3F1A);
  static const Color onSecondaryDark = Color(0xFFFEF3C7);
  static const Color secondaryContainerDark = Color(0xFF3D3414);
  static const Color onSecondaryContainerDark = Color(0xFFFEF3C7);

  // --- Neutrals / surfaces (dark) ---
  static const Color backgroundDark = Color(0xFF121212);
  static const Color onBackgroundDark = Color(0xFFF5F5F5);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  static const Color onSurfaceDark = Color(0xFFF5F5F5);
  static const Color surfaceVariantDark = Color(0xFF2C2C2C);
  static const Color onSurfaceVariantDark = Color(0xFFBDBDBD);
  static const Color outlineDark = Color(0xFF5C5C5C);
  static const Color outlineVariantDark = Color(0xFF3D3D3D);
  static const Color inverseSurfaceDark = Color(0xFFE8E8E8);
  static const Color onInverseSurfaceDark = Color(0xFF1A1A1A);

  // --- Semantic ---
  static const Color error = Color(0xFFB3261E);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFF9DEDC);
  static const Color onErrorContainer = Color(0xFF410E0B);
  static const Color errorDark = Color(0xFFF2B8B5);
  static const Color onErrorDark = Color(0xFF601410);
  static const Color errorContainerDark = Color(0xFF8C1D18);
  static const Color onErrorContainerDark = Color(0xFFF9DEDC);

  static const Color success = Color(0xFF1B7F4E);
  static const Color onSuccess = Color(0xFFFFFFFF);
  static const Color successContainer = Color(0xFFD6F0E2);
  static const Color onSuccessContainer = Color(0xFF05321C);
  static const Color successDark = Color(0xFF7DDBA8);
  static const Color onSuccessDark = Color(0xFF00391F);
  static const Color successContainerDark = Color(0xFF0F5C38);
  static const Color onSuccessContainerDark = Color(0xFFD6F0E2);

  static const Color warning = Color(0xFFB76E00);
  static const Color onWarning = Color(0xFFFFFFFF);
  static const Color warningContainer = Color(0xFFFFE7C2);
  static const Color onWarningContainer = Color(0xFF3A2100);
  static const Color warningDark = Color(0xFFFFB95C);
  static const Color onWarningDark = Color(0xFF3A2100);
  static const Color warningContainerDark = Color(0xFF7A4A00);
  static const Color onWarningContainerDark = Color(0xFFFFE7C2);

  static const Color info = Color(0xFF2F5F8A);
  static const Color onInfo = Color(0xFFFFFFFF);
  static const Color infoContainer = Color(0xFFD6E6F5);
  static const Color onInfoContainer = Color(0xFF0A2033);
  static const Color infoDark = Color(0xFF9DC3EA);
  static const Color onInfoDark = Color(0xFF0A2033);
  static const Color infoContainerDark = Color(0xFF1B3F5C);
  static const Color onInfoContainerDark = Color(0xFFD6E6F5);
}
