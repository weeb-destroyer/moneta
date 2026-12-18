import 'dart:convert';

import 'package:data/src/user/local_storage/user_manager.dart';
import 'package:data/src/user/local_storage/user_orm.dart';
import 'package:data/src/user/remote_client/user_api_client.dart';
import 'package:data/src/user/user_repository.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:mockito/mockito.dart';
import 'package:test/test.dart';

import '../support/mock_setup.dart';

void main() {
  setUpAll(setUpTestMocks);
  late MockUserApiClient client;
  late MockFlutterSecureStorage storage;
  late UserManager manager;
  late UserRepositoryImpl repository;

  setUp(() {
    client = MockUserApiClient();
    storage = MockFlutterSecureStorage();
    manager = UserManager(storage);
    repository = UserRepositoryImpl(client, manager);
  });

  test('returns and persists the complete user profile', () async {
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
    when(storage.read(key: 'user_profile')).thenAnswer((_) async => null);
    when(client.get()).thenAnswer((_) async => dto);
    when(storage.write(key: 'user_profile', value: anyNamed('value'))).thenAnswer((_) async {});

    final result = await repository.get().run();

    result.match((failure) => fail('Expected a user, received $failure'), (user) {
      expect(
        user,
        const User(
          id: UserId(1),
          code: 'USER001',
          name: 'Moneta User',
          role: 'SUPERVISOR',
          roleName: 'Supervisor',
          profilePicture: 'https://example.com/profile.jpg',
          email: 'user@example.com',
          phoneNumber: '0901234567',
        ),
      );
    });
    final encoded =
        verify(storage.write(key: 'user_profile', value: captureAnyNamed('value'))).captured.single as String;
    final saved = UserOrm.fromJson(jsonDecode(encoded) as Map<String, dynamic>);
    expect(saved.id, dto.id);
    expect(saved.code, dto.code);
    expect(saved.name, dto.name);
    expect(saved.role, dto.role);
    expect(saved.roleName, dto.roleName);
    expect(saved.profilePicture, dto.profilePicture);
    expect(saved.email, dto.email);
    expect(saved.phoneNumber, dto.phoneNumber);
  });

  test('maps API failures and does not persist a user', () async {
    when(storage.read(key: 'user_profile')).thenAnswer((_) async => null);
    when(client.get()).thenAnswer((_) async => throw const NetworkException('Offline'));

    final result = await repository.get().run();

    result.match((failure) {
      expect(failure, isA<UserUnknownFailure>());
      expect(failure.type, FailureType.network);
    }, (_) => fail('Expected the request to fail'));
    verifyNever(storage.write(key: anyNamed('key'), value: anyNamed('value')));
  });

  test('maps persistence failures after a successful response', () async {
    when(storage.read(key: 'user_profile')).thenAnswer((_) async => null);
    when(client.get()).thenAnswer(
      (_) async =>
          const UserDto(id: 1, code: 'USER001', name: 'Moneta User', role: 'SUPERVISOR', roleName: 'Supervisor'),
    );
    when(
      storage.write(key: 'user_profile', value: anyNamed('value')),
    ).thenAnswer((_) async => throw const DatabaseException('Unable to save user'));

    final result = await repository.get().run();

    result.match((failure) {
      expect(failure, isA<UserUnknownFailure>());
      expect(failure.debugMessage, contains('Unable to save user'));
    }, (_) => fail('Expected persistence to fail'));
    verify(storage.write(key: 'user_profile', value: anyNamed('value'))).called(1);
  });

  test('cache hit avoids API and writes', () async {
    when(storage.read(key: 'user_profile')).thenAnswer(
      (_) async => jsonEncode(
        UserOrm(
          id: 1,
          code: 'CACHED001',
          name: 'Cached',
          role: 'USER',
          roleName: 'Member',
          email: 'cached@example.com',
          phoneNumber: '0901234567',
        ).toJson(),
      ),
    );
    final result = await repository.get().run();
    result.match((f) => fail('$f'), (user) {
      expect(user.code, 'CACHED001');
      expect(user.name, 'Cached');
      expect(user.email, 'cached@example.com');
      expect(user.phoneNumber, '0901234567');
    });
    verifyNever(client.get());
    verifyNever(storage.write(key: anyNamed('key'), value: anyNamed('value')));
  });

  test('forced refresh replaces cached profile', () async {
    when(
      storage.read(key: 'user_profile'),
    ).thenAnswer((_) async => jsonEncode(UserOrm(id: 1, name: 'Old', role: 'USER', roleName: 'Member').toJson()));
    when(client.get()).thenAnswer(
      (_) async => const UserDto(id: 1, code: 'USER001', name: 'New', role: 'SUPERVISOR', roleName: 'Supervisor'),
    );
    when(storage.write(key: 'user_profile', value: anyNamed('value'))).thenAnswer((_) async {});
    final result = await repository.get(forceRefresh: true).run();
    result.match((f) => fail('$f'), (user) => expect(user.role, 'SUPERVISOR'));
    verify(client.get()).called(1);
    final encoded =
        verify(storage.write(key: 'user_profile', value: captureAnyNamed('value'))).captured.single as String;
    expect(UserOrm.fromJson(jsonDecode(encoded) as Map<String, dynamic>).name, 'New');
  });

  test('forced refresh falls back to cache when API fails', () async {
    when(
      storage.read(key: 'user_profile'),
    ).thenAnswer((_) async => jsonEncode(UserOrm(id: 1, name: 'Cached', role: 'USER', roleName: 'Member').toJson()));
    when(client.get()).thenAnswer((_) async => throw const NetworkException('Offline'));
    final result = await repository.get(forceRefresh: true).run();
    result.match((f) => fail('$f'), (user) => expect(user.name, 'Cached'));
    verify(client.get()).called(1);
    verifyNever(storage.write(key: anyNamed('key'), value: anyNamed('value')));
  });

  test('forced refresh without cache returns API failure', () async {
    when(storage.read(key: 'user_profile')).thenAnswer((_) async => null);
    when(client.get()).thenAnswer((_) async => throw const NetworkException('Offline'));
    final result = await repository.get(forceRefresh: true).run();
    result.match((f) => expect(f.type, FailureType.network), (_) => fail('Expected failure'));
  });
}
