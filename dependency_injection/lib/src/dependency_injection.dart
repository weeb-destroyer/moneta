import 'package:data/data.dart';
import 'package:domain/domain.dart';

/// Coordinates data-layer and domain-layer dependency registration.
class DependencyInjection {
  /// Creates a dependency initializer.
  DependencyInjection();

  /// Whether domain providers have already been registered by this initializer.
  bool _domainInitialized = false;

  /// Initializes services with optional Supabase credentials selected before restoration.
  Future<void> init({String? supabaseUrl, String? supabaseAnonKey}) async {
    await Data().init(supabaseUrl: supabaseUrl, supabaseAnonKey: supabaseAnonKey);
    if (!_domainInitialized) {
      await Domain().init();
      _domainInitialized = true;
    }
  }
}
