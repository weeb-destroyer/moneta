import 'dart:async';

import 'package:data/src/base/base.dart';
import 'package:domain/domain.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:test/test.dart';

class _TestRemoteClient extends RemoteClient {
  const _TestRemoteClient(super.client);
}

class _TestPageInput with PaginationInputDto {
  const _TestPageInput({required this.skipCount, required this.maxResultCount});

  @override
  final int skipCount;

  @override
  final int maxResultCount;
}

void main() {
  late SupabaseClient supabaseClient;
  late _TestRemoteClient remoteClient;

  setUp(() {
    supabaseClient = SupabaseClient('https://example.supabase.co', 'anon-key');
    remoteClient = _TestRemoteClient(supabaseClient);
  });

  tearDown(() async {
    await supabaseClient.dispose();
  });

  group('RemoteClient.run', () {
    test('returns action result on success', () async {
      final value = await remoteClient.run(() async => 'ok');
      expect(value, 'ok');
    });

    test('rethrows existing BaseException unchanged', () async {
      const expected = DomainException(42);
      await expectLater(remoteClient.run<void>(() async => throw expected), throwsA(same(expected)));
    });

    test('maps AuthRetryableFetchException to NetworkException', () async {
      await expectLater(
        remoteClient.run<void>(() async => throw AuthRetryableFetchException(message: 'offline')),
        throwsA(isA<NetworkException>().having((e) => e.message, 'message', 'offline')),
      );
    });

    test('maps AuthException to AuthenticationException', () async {
      await expectLater(
        remoteClient.run<void>(() async => throw const AuthException('invalid token')),
        throwsA(isA<AuthenticationException>().having((e) => e.message, 'message', 'invalid token')),
      );
    });

    test('maps PostgrestException to DatabaseException', () async {
      await expectLater(
        remoteClient.run<void>(
          () async => throw const PostgrestException(message: 'violates constraint', code: '23505', details: 'dup'),
        ),
        throwsA(isA<DatabaseException>().having((e) => e.message, 'message', '23505 | violates constraint - dup')),
      );
    });

    test('maps unauthorized PostgrestException to AuthenticationException', () async {
      await expectLater(
        remoteClient.run<void>(() async => throw const PostgrestException(message: 'JWT expired', code: 'PGRST301')),
        throwsA(isA<AuthenticationException>().having((e) => e.message, 'message', 'PGRST301 | JWT expired')),
      );
    });

    test('maps StorageException 401 to AuthenticationException and others to ServerException', () async {
      await expectLater(
        remoteClient.run<void>(() async => throw const StorageException('denied', statusCode: '401')),
        throwsA(isA<AuthenticationException>()),
      );
      await expectLater(
        remoteClient.run<void>(() async => throw const StorageException('boom', statusCode: '500')),
        throwsA(isA<ServerException>()),
      );
    });

    test('maps FunctionException 401 to AuthenticationException and others to ServerException', () async {
      await expectLater(
        remoteClient.run<void>(() async => throw const FunctionException(status: 401, reasonPhrase: 'Unauthorized')),
        throwsA(isA<AuthenticationException>()),
      );
      await expectLater(
        remoteClient.run<void>(() async => throw const FunctionException(status: 500, reasonPhrase: 'Internal Error')),
        throwsA(isA<ServerException>()),
      );
    });

    test('maps TimeoutException and http.ClientException to NetworkException', () async {
      await expectLater(
        remoteClient.run<void>(() async => throw TimeoutException('timed out')),
        throwsA(isA<NetworkException>()),
      );
      await expectLater(
        remoteClient.run<void>(() async => throw http.ClientException('socket closed')),
        throwsA(isA<NetworkException>().having((e) => e.message, 'message', 'socket closed')),
      );
    });

    test('maps unexpected errors to ServerException', () async {
      await expectLater(
        remoteClient.run<void>(() async => throw const FormatException('bad json')),
        throwsA(isA<ServerException>()),
      );
    });
  });

  group('RemoteClient.pageRange', () {
    test('computes inclusive range bounds from PaginationInputDto', () {
      expect(remoteClient.pageRange(const _TestPageInput(skipCount: 0, maxResultCount: 20)), (from: 0, to: 19));
      expect(remoteClient.pageRange(const _TestPageInput(skipCount: 40, maxResultCount: 10)), (from: 40, to: 49));
    });

    test('throws ArgumentError for invalid pagination coordinates', () {
      expect(
        () => remoteClient.pageRange(const _TestPageInput(skipCount: -1, maxResultCount: 20)),
        throwsArgumentError,
      );
      expect(() => remoteClient.pageRange(const _TestPageInput(skipCount: 0, maxResultCount: 0)), throwsArgumentError);
    });
  });

  group('RemoteClient.toPaginatedDto', () {
    test('maps PostgrestResponse rows and count into PaginatedResultDto', () {
      const response = PostgrestResponse<List<Map<String, dynamic>>>(
        data: [
          {'id': 1},
          {'id': 2},
        ],
        count: 42,
      );

      final result = remoteClient.toPaginatedDto<int>(response, (json) => json['id'] as int);

      expect(result.items, [1, 2]);
      expect(result.totalCount, 42);
    });
  });
}
