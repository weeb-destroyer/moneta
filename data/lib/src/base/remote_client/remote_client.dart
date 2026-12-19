import 'dart:async';

import 'package:domain/domain.dart';
import 'package:http/http.dart' as http;
import 'package:shared/shared.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'paginated_result_dto.dart';
import 'pagination_input_dto.dart';

/// Base class for Supabase-backed remote API clients.
///
/// Subclasses execute queries through [client] inside [run] so Supabase,
/// transport, and decoding errors are mapped consistently to [BaseException]s.
abstract class RemoteClient {
  /// Tag used for failures logged by this client.
  static const _logTag = 'RemoteClient';

  /// PostgREST JWT / unauthorized error code prefix.
  static const _jwtErrorCodePrefix = 'PGRST3';

  /// HTTP 401 status code string reported by Supabase exceptions.
  static const _statusUnauthorized = '401';

  /// HTTP 401 numeric status code reported by Supabase function exceptions.
  static const _statusUnauthorizedCode = 401;

  /// Creates a remote client backed by [client].
  const RemoteClient(this.client);

  /// The Supabase client used to execute remote operations.
  final SupabaseClient client;

  /// Executes [action] and converts technical failures into [BaseException]s.
  ///
  /// Throws [AuthenticationException] for auth or HTTP 401/JWT failures,
  /// [NetworkException] for transport and timeout errors, [DatabaseException]
  /// for PostgREST query errors, and [ServerException] for other unexpected
  /// service or decoding failures.
  Future<T> run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on BaseException {
      rethrow;
    } on AuthRetryableFetchException catch (error, stackTrace) {
      Logger.error(error.message, tag: _logTag, error: error, stackTrace: stackTrace);
      throw NetworkException(error.message);
    } on AuthException catch (error, stackTrace) {
      Logger.error(error.message, tag: _logTag, error: error, stackTrace: stackTrace);
      throw AuthenticationException(error.message);
    } on PostgrestException catch (error, stackTrace) {
      final message = _formatPostgrestError(error);
      Logger.error(message, tag: _logTag, error: error, stackTrace: stackTrace);
      if (_isUnauthorizedPostgrestError(error)) {
        throw AuthenticationException(message);
      }
      throw DatabaseException(message);
    } on StorageException catch (error, stackTrace) {
      Logger.error(error.message, tag: _logTag, error: error, stackTrace: stackTrace);
      if (error.statusCode == _statusUnauthorized) {
        throw AuthenticationException(error.message);
      }
      throw ServerException(error.message);
    } on FunctionException catch (error, stackTrace) {
      final message = error.reasonPhrase ?? 'Supabase function invocation failed (${error.status}).';
      Logger.error(message, tag: _logTag, error: error, stackTrace: stackTrace);
      if (error.status == _statusUnauthorizedCode) {
        throw AuthenticationException(message);
      }
      throw ServerException(message);
    } on TimeoutException catch (error, stackTrace) {
      const message = 'The request to Supabase timed out.';
      Logger.error(message, tag: _logTag, error: error, stackTrace: stackTrace);
      throw const NetworkException(message);
    } on http.ClientException catch (error, stackTrace) {
      Logger.error(error.message, tag: _logTag, error: error, stackTrace: stackTrace);
      throw NetworkException(error.message);
    } on Object catch (error, stackTrace) {
      Logger.error('Unexpected Supabase remote client failure.', tag: _logTag, error: error, stackTrace: stackTrace);
      Error.throwWithStackTrace(ServerException('The remote service returned an invalid response: $error'), stackTrace);
    }
  }

  /// Computes the inclusive Supabase `.range(from, to)` bounds for [input].
  ///
  /// Throws an [ArgumentError] when `skipCount` is negative or
  /// `maxResultCount` is not positive.
  ({int from, int to}) pageRange(PaginationInputDto input) {
    if (input.skipCount < 0) {
      throw ArgumentError.value(input.skipCount, 'input.skipCount', 'must not be negative');
    }
    if (input.maxResultCount <= 0) {
      throw ArgumentError.value(input.maxResultCount, 'input.maxResultCount', 'must be greater than zero');
    }
    return (from: input.skipCount, to: input.skipCount + input.maxResultCount - 1);
  }

  /// Decodes a counted [PostgrestResponse] into a [PaginatedResultDto].
  PaginatedResultDto<T> toPaginatedDto<T>(
    PostgrestResponse<List<Map<String, dynamic>>> response,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    return PaginatedResultDto<T>(
      items: response.data.map(fromJson).toList(growable: false),
      totalCount: response.count,
    );
  }

  static bool _isUnauthorizedPostgrestError(PostgrestException error) {
    final code = error.code;
    return code != null && (code == _statusUnauthorized || code.startsWith(_jwtErrorCodePrefix));
  }

  static String _formatPostgrestError(PostgrestException error) {
    final buffer = StringBuffer();
    if (error.code != null && error.code!.isNotEmpty) {
      buffer.write('${error.code} | ');
    }
    buffer.write(error.message);
    if (error.details != null && error.details.toString().isNotEmpty) {
      buffer.write(' - ${error.details}');
    }
    return buffer.toString();
  }
}
