import 'package:adithya_security_services/app/config/app_config.dart';
import 'package:adithya_security_services/app/config/app_environment.dart';
import 'package:injectable/injectable.dart';

/// Registers environment configuration in the composition root.
///
/// Requires [AppEnvironment.initialize] to have run in bootstrap first.
/// Resolve the active flavor via [AppConfig.flavor] or [AppEnvironment.flavor]
/// (enums are not registered directly in GetIt).
@module
abstract class ConfigModule {
  @lazySingleton
  AppConfig config() => AppEnvironment.config;
}
