import 'package:data/src/user/local_storage/user_manager.dart';
import 'package:data/src/user/remote_client/user_api_client.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mockito/annotations.dart';

export 'mock_setup.mocks.dart';

/// Registers shared mock types for data-layer unit tests.
///
/// Call with `setUpAll(setUpTestMocks)` before constructing or stubbing mocks.
@GenerateNiceMocks([
  MockSpec<UserApiClient>(),
  MockSpec<UserManager>(),
  MockSpec<FlutterSecureStorage>(),
  MockSpec<firebase_auth.FirebaseAuth>(as: #MockFirebaseAuth),
  MockSpec<firebase_auth.UserCredential>(as: #MockFirebaseUserCredential),
  MockSpec<firebase_auth.User>(as: #MockFirebaseUser),
])
void setUpTestMocks() {}
