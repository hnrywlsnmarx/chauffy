import 'package:chauffy/data/models/app_role.dart';
import 'package:chauffy/data/models/profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppRole.tryParse', () {
    test('parses known roles', () {
      expect(AppRole.tryParse('driver'), AppRole.driver);
      expect(AppRole.tryParse('director'), AppRole.director);
      expect(AppRole.tryParse('admin'), AppRole.admin);
    });

    test('returns null for unknown or missing role', () {
      expect(AppRole.tryParse('owner'), isNull);
      expect(AppRole.tryParse('Driver'), isNull);
      expect(AppRole.tryParse(null), isNull);
    });
  });

  group('Profile.fromJson', () {
    test('maps database row', () {
      final profile = Profile.fromJson({
        'id': 'u1',
        'full_name': '  Supir (Test)  ',
        'role': 'driver',
        'is_active': true,
      });
      expect(profile.id, 'u1');
      expect(profile.fullName, 'Supir (Test)');
      expect(profile.role, AppRole.driver);
      expect(profile.isActive, isTrue);
    });

    test('handles null name, unknown role and non-true active flag', () {
      final profile = Profile.fromJson({
        'id': 'u2',
        'full_name': null,
        'role': 'unknown',
        'is_active': null,
      });
      expect(profile.fullName, '');
      expect(profile.role, isNull);
      expect(profile.isActive, isFalse);
    });
  });
}
