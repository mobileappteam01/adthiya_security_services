import 'package:adithya_security_services/core/di/injection.config.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

/// Application-wide service locator.
///
/// Prefer constructor injection in application code. Resolve from [getIt]
/// only at the composition root (bootstrap, router factories, tests).
final GetIt getIt = GetIt.instance;

/// Configures GetIt using Injectable code generation.
///
/// Generates registrations from `@injectable` / `@module` annotations across
/// `lib/`. Call once during bootstrap, after framework bindings and storage
/// initialization, and before [runApp].
@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: false,
  asExtension: true,
)
Future<void> configureDependencies() async => getIt.init();
