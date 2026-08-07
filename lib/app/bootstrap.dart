import 'package:adithya_security_services/app/app.dart';
import 'package:adithya_security_services/app/config/app_environment.dart';
import 'package:adithya_security_services/app/config/app_flavor.dart';
import 'package:adithya_security_services/app/router/app_router.dart';
import 'package:adithya_security_services/app/theme/app_theme_cubit.dart';
import 'package:adithya_security_services/core/di/injection.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Application entry bootstrap.
///
/// Reserved for framework initialization only (bindings, DI, storage,
/// environment/flavor setup). Feature logic must not live here.
Future<void> bootstrap({AppFlavor? flavor}) async {
  WidgetsFlutterBinding.ensureInitialized();

  AppEnvironment.initialize(flavor: flavor);

  await Hive.initFlutter();
  await configureDependencies();

  final themeCubit = getIt<AppThemeCubit>();
  await themeCubit.hydrate();

  final appRouter = getIt<AppRouter>();
  runApp(
    BlocProvider<AppThemeCubit>.value(
      value: themeCubit,
      child: App(routerConfig: appRouter.router),
    ),
  );
}
