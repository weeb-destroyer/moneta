// ignore_for_file: non_constant_identifier_names

import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:app_lints/src/avoid_json_parser_lint.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidJsonParserForVoidRemoteCallsTest);
  });
}

@reflectiveTest
class AvoidJsonParserForVoidRemoteCallsTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidJsonParserForVoidRemoteCalls();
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

  Future<void> test_get_void_withParser_reports() async {
    final code = _source("client.get<void>('/result', jsonParser: (_) {});");
    final argument = 'jsonParser: (_) {}';
    await assertDiagnostics(code, [
      lint(code.indexOf(argument), argument.length, correctionContains: 'Remove jsonParser'),
    ]);
  }

  Future<void> test_post_void_withParser_reports() async {
    final code = _source("client.post<void>('/result', jsonParser: (_) {});");
    final argument = 'jsonParser: (_) {}';
    await assertDiagnostics(code, [lint(code.indexOf(argument), argument.length)]);
  }

  Future<void> test_inferredVoid_withParser_reports() async {
    final code = _source("final Future<void> result = client.get('/result', jsonParser: (_) {});");
    final argument = 'jsonParser: (_) {}';
    await assertDiagnostics(code, [lint(code.indexOf(argument), argument.length)]);
  }

  Future<void> test_void_withoutParser_doesNotReport() async {
    await assertNoDiagnostics(_source("client.get<void>('/result');"));
  }

  Future<void> test_void_withNullParser_doesNotReport() async {
    await assertNoDiagnostics(_source("client.get<void>('/result', jsonParser: null);"));
  }

  Future<void> test_nonVoid_withParser_doesNotReport() async {
    await assertNoDiagnostics(_source("client.get<ResultDto>('/result', jsonParser: (_) => ResultDto());"));
  }

  Future<void> test_unrelatedClass_doesNotReport() async {
    await assertNoDiagnostics(r'''
      class BaseClient {
        void get<T>({Object? jsonParser}) {}
      }

      void request(BaseClient client) {
        client.get<void>(jsonParser: () {});
      }
''');
  }

  Future<void> test_inheritedMethod_withParser_reports() async {
    final code = _source("client.get<void>('/result', jsonParser: (_) {});", clientType: 'DerivedClient');
    final argument = 'jsonParser: (_) {}';
    await assertDiagnostics(code, [lint(code.indexOf(argument), argument.length)]);
  }

  Future<void> test_otherMethod_doesNotReport() async {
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
