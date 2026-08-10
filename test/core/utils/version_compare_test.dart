import 'package:adithya_security_services/core/utils/version_compare.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('VersionCompare', () {
    test('detects older major/minor/patch', () {
      expect(VersionCompare.isOlderThan('1.0.0', '1.2.0'), isTrue);
      expect(VersionCompare.isOlderThan('1.2.0', '1.2.1'), isTrue);
      expect(VersionCompare.isOlderThan('0.9.9', '1.0.0'), isTrue);
    });

    test('equal versions are not older', () {
      expect(VersionCompare.isOlderThan('1.2.0', '1.2.0'), isFalse);
      expect(VersionCompare.compare('1.2.0', '1.2.0'), 0);
    });

    test('newer current is not older', () {
      expect(VersionCompare.isOlderThan('1.3.0', '1.2.0'), isFalse);
      expect(VersionCompare.compare('1.10.0', '1.2.0'), greaterThan(0));
    });

    test('pads missing segments as zero', () {
      expect(VersionCompare.isOlderThan('1.0', '1.0.1'), isTrue);
      expect(VersionCompare.compare('1.0.0', '1.0'), 0);
    });
  });
}
