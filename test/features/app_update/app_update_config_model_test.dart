import 'package:adithya_security_services/core/utils/media_url_resolver.dart';
import 'package:adithya_security_services/features/app_update/data/models/app_update_config_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppUpdateConfigModel', () {
    test('parses optional update payload and resolves image', () {
      final model = AppUpdateConfigModel.fromJson(
        <String, dynamic>{
          'success': true,
          'data': <String, dynamic>{
            'image': '/storage/app-updates/banner.jpg',
            'title': 'New version available',
            'description': 'Please update for the latest features.',
            'version': '1.2.0',
            'force_update': false,
            'update_to': 'both',
            'applies_to_platform': true,
            'store_url': 'https://play.google.com/store/apps/details?id=com.example',
            'android_link': 'https://play.google.com/store/apps/details?id=com.example',
            'ios_link': 'https://apps.apple.com/app/id000000',
            'submit_text': 'Update Now',
            'ignore_text': 'Later',
          },
        },
        resolveImageUrl: (path) => MediaUrlResolver.resolve(
          path,
          storageBaseUrl: 'https://prodemo.in/adithya/storage/',
        ),
      );

      expect(model.forceUpdate, isFalse);
      expect(model.version, '1.2.0');
      expect(model.appliesToPlatform, isTrue);
      expect(
        model.imageUrl,
        'https://prodemo.in/adithya/storage/app-updates/banner.jpg',
      );
      expect(model.submitText, 'Update Now');
      expect(model.ignoreText, 'Later');

      final entity = model.toEntity();
      expect(
        entity.effectiveStoreUrl,
        'https://play.google.com/store/apps/details?id=com.example',
      );
    });

    test('parses force update payload', () {
      final model = AppUpdateConfigModel.fromJson(
        <String, dynamic>{
          'data': <String, dynamic>{
            'title': 'Update required',
            'description': 'You must update to continue.',
            'version': '2.0.0',
            'force_update': true,
            'update_to': 'android',
            'applies_to_platform': true,
            'android_link': 'https://play.google.com/store',
            'submit_text': 'Update',
            'ignore_text': 'Later',
          },
        },
        resolveImageUrl: (_) => null,
      );

      expect(model.forceUpdate, isTrue);
      expect(model.toEntity().forceUpdate, isTrue);
      expect(
        model.toEntity().effectiveStoreUrl,
        'https://play.google.com/store',
      );
    });
  });
}
