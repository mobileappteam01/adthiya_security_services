import 'package:adithya_security_services/app/app.dart';
import 'package:adithya_security_services/app/router/app_router.dart';
import 'package:adithya_security_services/core/di/injection.dart';
import 'package:flutter/widgets.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Application entry bootstrap.
///
/// Reserved for framework initialization only (bindings, DI, storage,
/// environment/flavor setup). Feature logic must not live here.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await configureDependencies();

  final appRouter = getIt<AppRouter>();
  runApp(App(routerConfig: appRouter.router));
}
