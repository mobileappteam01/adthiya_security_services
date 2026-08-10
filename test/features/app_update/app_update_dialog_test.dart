import 'package:adithya_security_services/features/app_update/domain/entities/app_update_config.dart';
import 'package:adithya_security_services/features/app_update/presentation/widgets/app_update_dialog.dart';
import 'package:adithya_security_services/shared/widgets/app_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  AppUpdatePrompt prompt({required bool forceUpdate}) {
    return AppUpdatePrompt(
      config: AppUpdateConfig(
        title: forceUpdate ? 'Update required' : 'New version available',
        description: 'Please update the app.',
        version: '1.2.0',
        forceUpdate: forceUpdate,
        updateTo: 'android',
        appliesToPlatform: true,
        submitText: 'Update Now',
        ignoreText: 'Later',
        storeUrl: 'https://example.com/store',
      ),
      currentVersion: '1.0.0',
    );
  }

  testWidgets('force update hides Later and is non-dismissible', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  showAppUpdateDialog(
                    context,
                    prompt: prompt(forceUpdate: true),
                  );
                },
                child: const Text('Open'),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Update required'), findsOneWidget);
    expect(find.text('Update Now'), findsOneWidget);
    expect(find.text('Later'), findsNothing);

    // System back should not dismiss force update.
    final handled = await tester.binding.handlePopRoute();
    expect(handled, isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Update required'), findsOneWidget);
  });

  testWidgets('optional update shows Later and can be dismissed', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  showAppUpdateDialog(
                    context,
                    prompt: prompt(forceUpdate: false),
                  );
                },
                child: const Text('Open'),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('New version available'), findsOneWidget);
    expect(find.text('Later'), findsOneWidget);

    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();
    expect(find.text('New version available'), findsNothing);
  });

  testWidgets('shows network image when imageUrl is present', (tester) async {
    final withImage = AppUpdatePrompt(
      config: const AppUpdateConfig(
        title: 'New version available',
        description: 'Please update the app.',
        version: '1.2.0',
        forceUpdate: false,
        updateTo: 'android',
        appliesToPlatform: true,
        submitText: 'Update Now',
        ignoreText: 'Later',
        storeUrl: 'https://example.com/store',
        imageUrl:
            'https://prodemo.in/adithya/storage/app-updates/banner.jpg',
      ),
      currentVersion: '1.0.0',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppUpdateDialog(prompt: withImage),
        ),
      ),
    );

    expect(find.byType(AppNetworkImage), findsOneWidget);
    final image = tester.widget<AppNetworkImage>(find.byType(AppNetworkImage));
    expect(
      image.url,
      'https://prodemo.in/adithya/storage/app-updates/banner.jpg',
    );
  });
}
