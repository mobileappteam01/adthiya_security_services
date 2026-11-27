import 'package:adithya_security_services/app/app.dart';
import 'package:adithya_security_services/app/config/app_environment.dart';
import 'package:adithya_security_services/app/config/app_flavor.dart';
import 'package:adithya_security_services/app/theme/app_theme_cubit.dart';
import 'package:adithya_security_services/core/storage/local/local_storage.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  setUp(() {
    AppEnvironment.initialize(flavor: AppFlavor.development);
  });

  tearDown(AppEnvironment.resetForTest);

  testWidgets('App builds with injected router config', (tester) async {
    final router = GoRouter(
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (context, state) => const SizedBox.shrink(),
        ),
      ],
    );

    await tester.pumpWidget(
      BlocProvider(
        create: (_) => AppThemeCubit(_MemoryLocalStorage()),
        child: App(routerConfig: router),
      ),
    );

    expect(find.byType(App), findsOneWidget);
  });
}

class _MemoryLocalStorage implements LocalStorage {
  final Map<String, Map<String, Object?>> _boxes = {};

  @override
  Future<void> save<T>(String box, String key, T value) async {
    _boxes.putIfAbsent(box, () => <String, Object?>{})[key] = value;
  }

  @override
  Future<T?> read<T>(String box, String key) async {
    return _boxes[box]?[key] as T?;
  }

  @override
  Future<void> delete(String box, String key) async {
    _boxes[box]?.remove(key);
  }

  @override
  Future<void> clear(String box) async {
    _boxes[box]?.clear();
  }

  @override
  Future<bool> contains(String box, String key) async {
    return _boxes[box]?.containsKey(key) ?? false;
  }
}
