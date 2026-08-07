import 'package:adithya_security_services/core/storage/local/hive_boxes.dart';
import 'package:adithya_security_services/core/storage/local/local_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// App-wide theme mode owner. Persists via [LocalStorage] (HiveBoxes.settings).
@LazySingleton()
class AppThemeCubit extends Cubit<ThemeMode> {
  AppThemeCubit(this._localStorage) : super(ThemeMode.light);

  static const String _themeModeKey = 'theme_mode';

  final LocalStorage _localStorage;

  /// Restores the persisted theme before [runApp].
  Future<void> hydrate() async {
    final raw = await _localStorage.read<String>(
      HiveBoxes.settings,
      _themeModeKey,
    );
    emit(_decode(raw) ?? ThemeMode.light);
  }

  /// Toggles between light and dark and persists immediately.
  Future<void> setDarkMode({required bool enabled}) async {
    final mode = enabled ? ThemeMode.dark : ThemeMode.light;
    if (state == mode) {
      return;
    }
    emit(mode);
    await _localStorage.save<String>(
      HiveBoxes.settings,
      _themeModeKey,
      mode.name,
    );
  }

  bool get isDarkMode => state == ThemeMode.dark;

  static ThemeMode? _decode(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    return switch (raw.trim().toLowerCase()) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => null,
    };
  }
}
