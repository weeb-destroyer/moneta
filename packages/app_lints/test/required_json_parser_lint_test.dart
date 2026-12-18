// ignore_for_file: non_constant_identifier_names

import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:app_lints/src/required_json_parser_lint.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(RequireJsonParserForNonVoidRemoteCallsTest);
  });
}

@reflectiveTest
class RequireJsonParserForNonVoidRemoteCallsTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = RequireJsonParserForNonVoidRemoteCalls();
    newPackage('data').addFile('lib/src/base/remote_client/base_client.dart', r'''
      class BaseClient {
        Future<T> get<T>(String path, {T Function(Object?)? jsonParser}) async => throw 0;

        Future<T> post<T>(String path, {T Function(Object?)? jsonParser}) async => throw 0;

        void close() {}
      }

      class DerivedClient extends BaseClient {}
''');
    super.setUp();
  }

  Future<void> test_get_explicitNonVoid_withoutParser() async {
    final code = _source("client.get<ResultDto>('/result');");
    await assertDiagnostics(code, [lint(code.indexOf('get<ResultDto>'), 3)]);
  }

  Future<void> test_post_explicitNonVoid_withoutParser() async {
    final code = _source("client.post<ResultDto>('/result');");
    await assertDiagnostics(code, [lint(code.indexOf('post<ResultDto>'), 4)]);
  }

  Future<void> test_get_inferredNonVoid_withoutParser() async {
    final code = _source("final Future<ResultDto> result = client.get('/result');");
    await assertDiagnostics(code, [lint(code.indexOf("get('/result')"), 3)]);
  }

  Future<void> test_get_dynamic_withoutParser() async {
    final code = _source("client.get<dynamic>('/result');");
    await assertDiagnostics(code, [lint(code.indexOf('get<dynamic>'), 3)]);
  }

  Future<void> test_get_nonVoid_withNullParser() async {
    final code = _source("client.get<ResultDto>('/result', jsonParser: null);");
    await assertDiagnostics(code, [lint(code.indexOf('get<ResultDto>'), 3, correctionContains: 'Pass jsonParser')]);
  }

  Future<void> test_get_nonVoid_withParser() async {
    await assertNoDiagnostics(_source("client.get<ResultDto>('/result', jsonParser: (_) => ResultDto());"));
  }

  Future<void> test_get_void_withoutParser() async {
    await assertNoDiagnostics(_source("client.get<void>('/result');"));
  }

  Future<void> test_get_void_withParser() async {
    await assertNoDiagnostics(_source("client.get<void>('/result', jsonParser: (_) {});"));
  }

  Future<void> test_post_void_withoutParser() async {
    await assertNoDiagnostics(_source("client.post<void>('/result');"));
  }

  Future<void> test_post_void_withParser() async {
    await assertNoDiagnostics(_source("client.post<void>('/result', jsonParser: (_) {});"));
  }

  Future<void> test_unrelatedClass_withoutParser() async {
    await assertNoDiagnostics(r'''
      class BaseClient {
        T get<T>() => throw 0;
      }

      void request(BaseClient client) {
        client.get<String>();
      }
''');
  }

  Future<void> test_inheritedMethod_withoutParser() async {
    final code = _source("client.get<ResultDto>('/result');", clientType: 'DerivedClient');
    await assertDiagnostics(code, [lint(code.indexOf('get<ResultDto>'), 3)]);
  }

  Future<void> test_otherBaseClientMethod() async {
    await assertNoDiagnostics(_source('client.close();'));
  }

  String _source(String statement, {String clientType = 'BaseClient'}) =>
      '''
      import 'package:data/src/base/remote_client/base_client.dart';

      class ResultDto {}

      void request($clientType client) {
        $statement
      }
''';
}
