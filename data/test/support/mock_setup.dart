import 'package:data/src/transaction/remote_client/transaction_api_client.dart';
import 'package:data/src/user/local_storage/user_manager.dart';
import 'package:data/src/user/remote_client/user_api_client.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mockito/annotations.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

export 'mock_setup.mocks.dart';

/// Registers shared mock types for data-layer unit tests.
///
/// Call with `setUpAll(setUpTestMocks)` before constructing or stubbing mocks.
@GenerateNiceMocks([
  MockSpec<TransactionApiClient>(),
  MockSpec<UserApiClient>(),
  MockSpec<UserManager>(),
  MockSpec<FlutterSecureStorage>(),
  MockSpec<supabase.GoTrueClient>(as: #MockGoTrueClient),
  MockSpec<supabase.Session>(as: #MockSupabaseSession),
])
void setUpTestMocks() {}
