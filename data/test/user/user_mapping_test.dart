import 'package:data/src/user/local_storage/user_orm.dart';
import 'package:data/src/user/remote_client/user_api_client.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:test/test.dart';

void main() {
  group('UserDto', () {
    test('maps a profile picture from JSON to the domain user', () {
      final user = UserDto.fromJson({
        'id': 1,
        'code': 'USER001',
        'name': 'Moneta User',
        'role': 'SUPERVISOR',
        'roleName': 'Supervisor',
        'profilePicture': 'https://example.com/profile.jpg',
        'email': 'user@example.com',
        'phoneNumber': '0901234567',
      }).toDomain();

      expect(user.id, const UserId(1));
      expect(user.code, 'USER001');
      expect(user.name, 'Moneta User');
      expect(user.role, 'SUPERVISOR');
      expect(user.roleName, 'Supervisor');
      expect(user.email, 'user@example.com');
      expect(user.phoneNumber, '0901234567');
      expect(user.profilePicture, 'https://example.com/profile.jpg');
    });

    test('accepts missing and null profile pictures', () {
      final missing = UserDto.fromJson({
        'id': 1,
        'code': 'USER001',
        'name': 'Moneta User',
        'role': 'SUPERVISOR',
        'roleName': 'Supervisor',
      });
      final explicitNull = UserDto.fromJson({
        'id': 1,
        'code': 'USER001',
        'name': 'Moneta User',
        'role': 'SUPERVISOR',
        'roleName': 'Supervisor',
        'profilePicture': null,
        'email': null,
        'phoneNumber': null,
      });

      expect(missing.profilePicture, isNull);
      expect(missing.toDomain().email, isNull);
      expect(missing.toDomain().phoneNumber, isNull);
      expect(explicitNull.toDomain().email, isNull);
      expect(explicitNull.toDomain().phoneNumber, isNull);
      expect(explicitNull.profilePicture, isNull);
    });

    test('rejects missing or null user codes', () {
      for (final payload in [
        {'id': 1, 'name': 'Moneta User', 'role': 'SUPERVISOR', 'roleName': 'Supervisor'},
        {'id': 1, 'code': null, 'name': 'Moneta User', 'role': 'SUPERVISOR', 'roleName': 'Supervisor'},
      ]) {
        expect(() => UserDto.fromJson(payload), throwsA(isA<TypeError>()));
      }
    });

    test('rejects missing or null required role values', () {
      final invalidPayloads = [
        {'id': 1, 'code': 'USER001', 'name': 'Moneta User', 'roleName': 'Supervisor'},
        {'id': 1, 'code': 'USER001', 'name': 'Moneta User', 'role': null, 'roleName': 'Supervisor'},
        {'id': 1, 'code': 'USER001', 'name': 'Moneta User', 'role': 'SUPERVISOR'},
        {'id': 1, 'code': 'USER001', 'name': 'Moneta User', 'role': 'SUPERVISOR', 'roleName': null},
      ];

      for (final payload in invalidPayloads) {
        expect(() => UserDto.fromJson(payload), throwsA(isA<TypeError>()));
      }
    });

    test('serializes the profile picture to JSON', () {
      const dto = UserDto(
        id: 1,
        code: 'USER001',
        name: 'Moneta User',
        role: 'SUPERVISOR',
        roleName: 'Supervisor',
        profilePicture: 'https://example.com/profile.jpg',
        email: 'user@example.com',
        phoneNumber: '0901234567',
      );

      expect(dto.toJson(), {
        'id': 1,
        'code': 'USER001',
        'name': 'Moneta User',
        'role': 'SUPERVISOR',
        'roleName': 'Supervisor',
        'profilePicture': 'https://example.com/profile.jpg',
        'email': 'user@example.com',
        'phoneNumber': '0901234567',
      });
    });
  });

  test('UserOrm preserves the profile picture in both mapping directions', () {
    const user = User(
      id: UserId(1),
      code: 'USER001',
      name: 'Moneta User',
      role: 'SUPERVISOR',
      roleName: 'Supervisor',
      profilePicture: 'https://example.com/profile.jpg',
      email: 'user@example.com',
      phoneNumber: '0901234567',
    );

    final orm = UserOrm.fromDomain(user);

    expect(orm.code, user.code);
    expect(orm.profilePicture, user.profilePicture);
    expect(orm.email, user.email);
    expect(orm.phoneNumber, user.phoneNumber);
    expect(orm.toDomain(), user);
  });

  test('UserOrm maps legacy records without a code to an empty code', () {
    final orm = UserOrm(id: 1, name: 'Moneta User', role: 'USER', roleName: 'Member');
    expect(orm.toDomain().code, isEmpty);
  });

  test('UserOrm preserves a null profile picture', () {
    const user = User(id: UserId(1), code: 'USER001', name: 'Moneta User', role: 'SUPERVISOR', roleName: 'Supervisor');

    expect(UserOrm.fromDomain(user).toDomain(), user);
  });
}
