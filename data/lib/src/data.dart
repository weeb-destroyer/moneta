/// Configures and initializes Moneta's data-layer services.
library;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data.config.dart';

/// Injectable providers for Data Module dependencies.
@module
abstract class DataModule {
  /// Supabase project URL supplied at compile time through `--dart-define=SUPABASE_URL`.
  static const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  /// Supabase anonymous/publishable key supplied at compile time through `--dart-define=SUPABASE_ANON_KEY`.
  static const _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Whether [Supabase.initialize] has completed for this process.
  static bool _supabaseInitialized = false;

  /// The secure key-value store used for local preferences and cached data.
  @singleton
  FlutterSecureStorage secureStorage() => const FlutterSecureStorage();

  /// Returns the shared [SupabaseClient] managed by [Supabase.instance].
  ///
  /// Throws a [StateError] when `SUPABASE_URL` or `SUPABASE_ANON_KEY` was not
  /// supplied at compile time or via [Data.init].
  @lazySingleton
  SupabaseClient supabaseClient() {
    if (!_supabaseInitialized) {
      throw StateError(
        'SUPABASE_URL and SUPABASE_ANON_KEY must be configured. '
        'Provide them with --dart-define=SUPABASE_URL=https://example.supabase.co '
        '--dart-define=SUPABASE_ANON_KEY=your-anon-key.',
      );
    }

    return Supabase.instance.client;
  }

  /// Supabase GoTrue authentication client driving Google OAuth and session lifecycle.
  @lazySingleton
  GoTrueClient goTrueClient(SupabaseClient client) => client.auth;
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
  /// Registers data services and initializes Supabase Auth when credentials are provided.
  ///
  /// When [supabaseUrl]/[supabaseAnonKey] and their `--dart-define` values are
  /// omitted, local storage initializes without requiring Supabase configuration
  /// until a Supabase-backed service is resolved.
  Future<void> init({String? supabaseUrl, String? supabaseAnonKey}) async {
    final rawUrl = (supabaseUrl ?? DataModule._supabaseUrl).trim();
    final rawAnonKey = (supabaseAnonKey ?? DataModule._supabaseAnonKey).trim();

    if (rawUrl.isNotEmpty && rawAnonKey.isNotEmpty && !DataModule._supabaseInitialized) {
      await Supabase.initialize(url: _normalizeSupabaseUrl(rawUrl), publishableKey: rawAnonKey);
      DataModule._supabaseInitialized = true;
    }

    if (!GetIt.instance.isRegistered<FlutterSecureStorage>()) {
      await config();
    }
  }
}
