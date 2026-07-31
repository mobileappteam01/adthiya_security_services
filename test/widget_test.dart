import 'package:adithya_security_services/app/app.dart';
import 'package:adithya_security_services/app/config/app_environment.dart';
import 'package:adithya_security_services/app/config/app_flavor.dart';
import 'package:flutter/widgets.dart';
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

    await tester.pumpWidget(App(routerConfig: router));

    expect(find.byType(App), findsOneWidget);
  });
}
