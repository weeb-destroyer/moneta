/// Configures and initializes Moneta's data-layer services.
library;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';
import 'package:supabase/supabase.dart';

import 'data.config.dart';

/// Injectable providers for Data Module dependencies.
@module
abstract class DataModule {
  /// Supabase project URL supplied at compile time through `--dart-define=SUPABASE_URL`.
  static const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  /// Supabase anonymous/publishable key supplied at compile time through `--dart-define=SUPABASE_ANON_KEY`.
  static const _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Supabase project URL selected before generated providers construct the client.
  static String? _configuredSupabaseUrl;

  /// Supabase anonymous/publishable key selected before generated providers construct the client.
  static String? _configuredSupabaseAnonKey;

  /// The secure key-value store used for local preferences and cached data.
  @singleton
  FlutterSecureStorage secureStorage() => const FlutterSecureStorage();

  /// Firebase Authentication instance driving session lifecycle and sign-in.
  @lazySingleton
  FirebaseAuth firebaseAuth() => FirebaseAuth.instance;

  /// Creates the shared [SupabaseClient] authenticated via Firebase Auth ID tokens.
  ///
  /// Throws a [StateError] when `SUPABASE_URL` or `SUPABASE_ANON_KEY` was not
  /// supplied at compile time or via [Data.init].
  @lazySingleton
  SupabaseClient supabaseClient(FirebaseAuth firebaseAuth) {
    final effectiveUrl = (_configuredSupabaseUrl ?? _supabaseUrl).trim();
    final effectiveAnonKey = (_configuredSupabaseAnonKey ?? _supabaseAnonKey).trim();
    if (effectiveUrl.isEmpty || effectiveAnonKey.isEmpty) {
      throw StateError(
        'SUPABASE_URL and SUPABASE_ANON_KEY must be configured. '
        'Provide them with --dart-define=SUPABASE_URL=https://example.supabase.co '
        '--dart-define=SUPABASE_ANON_KEY=your-anon-key.',
      );
    }

    return SupabaseClient(
      _normalizeSupabaseUrl(effectiveUrl),
      effectiveAnonKey,
      accessToken: () async => firebaseAuth.currentUser?.getIdToken(),
    );
  }
}

/// Validates and normalizes a Supabase project URL without a trailing slash.
String _normalizeSupabaseUrl(String url) {
  final normalized = normalizeApiBaseUrl(url);
  return normalized.endsWith('/') ? normalized.substring(0, normalized.length - 1) : normalized;
}

/// Registers generated data-layer dependencies in the shared [GetIt] instance.
@InjectableInit()
Future<void> config() async {
  GetIt.instance.init();
}

/// Entry point for configuring and restoring data-layer state.
class Data {
  /// Registers data services and configures optional Supabase credentials.
  ///
  /// When [supabaseUrl]/[supabaseAnonKey] and their `--dart-define` values are
  /// omitted, Firebase Auth and local storage initialize without requiring
  /// Supabase configuration until a remote client is resolved.
  Future<void> init({String? supabaseUrl, String? supabaseAnonKey}) async {
    final rawUrl = (supabaseUrl ?? DataModule._supabaseUrl).trim();
    final rawAnonKey = (supabaseAnonKey ?? DataModule._supabaseAnonKey).trim();

    DataModule._configuredSupabaseUrl = rawUrl.isEmpty ? null : _normalizeSupabaseUrl(rawUrl);
    DataModule._configuredSupabaseAnonKey = rawAnonKey.isEmpty ? null : rawAnonKey;

    if (!GetIt.instance.isRegistered<FlutterSecureStorage>()) {
      await config();
    }
  }
}
