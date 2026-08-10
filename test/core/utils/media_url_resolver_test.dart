import 'package:adithya_security_services/core/utils/media_url_resolver.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const storageBase = 'https://prodemo.in/adithya/storage/';

  group('MediaUrlResolver', () {
    test('returns null for empty paths', () {
      expect(
        MediaUrlResolver.resolve(null, storageBaseUrl: storageBase),
        isNull,
      );
      expect(
        MediaUrlResolver.resolve('  ', storageBaseUrl: storageBase),
        isNull,
      );
    });

    test('keeps absolute http(s) urls unchanged', () {
      expect(
        MediaUrlResolver.resolve(
          'https://cdn.example.com/a.jpg',
          storageBaseUrl: storageBase,
        ),
        'https://cdn.example.com/a.jpg',
      );
    });

    test('joins /storage/... paths onto storage base without duplication', () {
      expect(
        MediaUrlResolver.resolve(
          '/storage/app-updates/banner.jpg',
          storageBaseUrl: storageBase,
        ),
        'https://prodemo.in/adithya/storage/app-updates/banner.jpg',
      );
      expect(
        MediaUrlResolver.resolve(
          '/storage/employees/photos/xxx.jpg',
          storageBaseUrl: storageBase,
        ),
        'https://prodemo.in/adithya/storage/employees/photos/xxx.jpg',
      );
    });

    test('joins relative storage paths and bare relative paths', () {
      expect(
        MediaUrlResolver.resolve(
          'storage/app-updates/banner.jpg',
          storageBaseUrl: storageBase,
        ),
        'https://prodemo.in/adithya/storage/app-updates/banner.jpg',
      );
      expect(
        MediaUrlResolver.resolve(
          'employees/photos/xxx.jpg',
          storageBaseUrl: storageBase,
        ),
        'https://prodemo.in/adithya/storage/employees/photos/xxx.jpg',
      );
    });

    test('adds trailing slash to storage base when missing', () {
      expect(
        MediaUrlResolver.resolve(
          '/storage/app-updates/banner.jpg',
          storageBaseUrl: 'https://prodemo.in/adithya/storage',
        ),
        'https://prodemo.in/adithya/storage/app-updates/banner.jpg',
      );
    });
  });
}
