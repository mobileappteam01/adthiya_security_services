import 'package:adithya_security_services/core/utils/media_url_resolver.dart';
import 'package:adithya_security_services/features/guards/data/models/guard_employee_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('GuardEmployeeModel resolves photo_url via storage base', () {
    const storageBase = 'https://prodemo.in/adithya/storage/';
    final model = GuardEmployeeModel.fromJson(
      <String, dynamic>{
        'id': 12,
        'name': 'Suresh',
        'photo_url': '/storage/employees/photos/xxx.jpg',
        'attendance': const <dynamic>[],
      },
      resolvePhotoUrl: (path) => MediaUrlResolver.resolve(
        path,
        storageBaseUrl: storageBase,
      ),
    );

    expect(
      model.photoUrl,
      'https://prodemo.in/adithya/storage/employees/photos/xxx.jpg',
    );
  });
}
