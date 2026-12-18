// ignore_for_file: non_constant_identifier_names

import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:app_lints/src/hardcoded_strings_lint.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidUsingHardcodedStringsInWidgetsTest);
  });
}

@reflectiveTest
class AvoidUsingHardcodedStringsInWidgetsTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidUsingHardcodedStringsInWidgets();
    newPackage('flutter').addFile('lib/widgets.dart', "export 'src/widgets/framework.dart';");
    newPackage('flutter').addFile('lib/src/widgets/framework.dart', r'''
      abstract class Widget {}

      abstract class AutofillHints {
        static const String oneTimeCode = 'oneTimeCode';
      }

      class TestWidget extends Widget {
        TestWidget(Object? value, {Object? autofillHints, Object? label, Object? values, Widget Function()? builder});
      }
''');
    super.setUp();
  }

  Future<void> test_directString_reports() async {
    final code = _source("TestWidget('Hello');");
    await assertDiagnostics(code, [lint(code.indexOf("'Hello'"), 7)]);
  }

  Future<void> test_namedString_reports() async {
    final code = _source("TestWidget(null, label: 'Hello');");
    await assertDiagnostics(code, [lint(code.indexOf("'Hello'"), 7)]);
  }

  Future<void> test_emptyString_doesNotReport() async {
    await assertNoDiagnostics(_source("TestWidget('');"));
  }

  Future<void> test_whitespaceString_doesNotReport() async {
    await assertNoDiagnostics(_source("TestWidget(' ');"));
  }

  Future<void> test_singleCharacterString_doesNotReport() async {
    await assertNoDiagnostics(_source("TestWidget('*'); TestWidget('-'); TestWidget(' *'); TestWidget(' - ');"));
  }

  Future<void> test_twoCharacterString_reports() async {
    final code = _source("TestWidget('--'); TestWidget('OK');");
    await assertDiagnostics(code, [lint(code.indexOf("'--'"), 4), lint(code.indexOf("'OK'"), 4)]);
  }

  Future<void> test_rawString_reports() async {
    final code = _source(r"TestWidget(r'raw');");
    await assertDiagnostics(code, [lint(code.indexOf("r'raw'"), 6)]);
  }

  Future<void> test_multilineString_reports() async {
    final code = _source("TestWidget('''Hello\nworld''');");
    final literal = "'''Hello\nworld'''";
    await assertDiagnostics(code, [lint(code.indexOf(literal), literal.length)]);
  }

  Future<void> test_interpolation_reportsOnce() async {
    final code = _source(r"TestWidget('Hello $name');", parameters: 'String name');
    final literal = r"'Hello $name'";
    await assertDiagnostics(code, [lint(code.indexOf(literal), literal.length)]);
  }

  Future<void> test_interpolationWithOnlySingleCharacterSeparators_doesNotReport() async {
    await assertNoDiagnostics(
      _source(
        r"TestWidget('$a'); TestWidget('$a $b'); TestWidget('$a: '); TestWidget('$a: $b'); "
        r"TestWidget('$a - $b'); TestWidget('$a-$b'); TestWidget('$a - $b - $c');",
        parameters: 'String a, String b, String c',
      ),
    );
  }

  Future<void> test_interpolationWithMultiCharacterSeparator_reports() async {
    final code = _source(r"TestWidget('$a -- $b'); TestWidget('$a to $b');", parameters: 'String a, String b');
    final dashLiteral = r"'$a -- $b'";
    final wordLiteral = r"'$a to $b'";
    await assertDiagnostics(code, [
      lint(code.indexOf(dashLiteral), dashLiteral.length),
      lint(code.indexOf(wordLiteral), wordLiteral.length),
    ]);
  }

  Future<void> test_adjacentStrings_reportEachLiteral() async {
    final code = _source("TestWidget('Hello ' 'world');");
    await assertDiagnostics(code, [lint(code.indexOf("'Hello '"), 8), lint(code.indexOf("'world'"), 7)]);
  }

  Future<void> test_conditionalStrings_reportBothBranches() async {
    final code = _source("TestWidget(condition ? 'Active' : 'Inactive');", parameters: 'bool condition');
    await assertDiagnostics(code, [lint(code.indexOf("'Active'"), 8), lint(code.indexOf("'Inactive'"), 10)]);
  }

  Future<void> test_concatenatedString_reportsLiteral() async {
    final code = _source("TestWidget('Hello ' + name);", parameters: 'String name');
    await assertDiagnostics(code, [lint(code.indexOf("'Hello '"), 8)]);
  }

  Future<void> test_concatenatedSingleCharacterSeparator_doesNotReport() async {
    await assertNoDiagnostics(
      _source(
        "TestWidget(first + ': ' + second); TestWidget(first + ' - ' + second);",
        parameters: 'String first, String second',
      ),
    );
  }

  Future<void> test_nestedConfigurationString_reports() async {
    final code = '''
      import 'package:flutter/widgets.dart';

      class Configuration {
        Configuration({required this.label});
        final String label;
      }

      void build() {
        TestWidget(Configuration(label: 'Email'));
      }
''';
    await assertDiagnostics(code, [lint(code.indexOf("'Email'"), 7)]);
  }

  Future<void> test_collectionStrings_reportEachLiteral() async {
    final code = _source("TestWidget(null, values: <String>['One', 'Two']);");
    await assertDiagnostics(code, [lint(code.indexOf("'One'"), 5), lint(code.indexOf("'Two'"), 5)]);
  }

  Future<void> test_constantReference_reports() async {
    final code = '''
      import 'package:flutter/widgets.dart';

      const label = 'Hello';

            void build() {
        TestWidget(label);
      }
''';
    await assertDiagnostics(code, [lint(code.lastIndexOf('label'), 'label'.length)]);
  }

  Future<void> test_singleCharacterConstantReference_doesNotReport() async {
    final code = '''
      import 'package:flutter/widgets.dart';

      const separator = '-';

      void build() {
        TestWidget(separator);
      }
''';
    await assertNoDiagnostics(code);
  }

  Future<void> test_staticConstantReference_doesNotReport() async {
    final code = '''
      import 'package:flutter/widgets.dart';

      abstract class Failure {
        static const failureCode = 'FAILURE_CODE';
      }

      void build() {
        TestWidget(Failure.failureCode);
      }
''';
    await assertNoDiagnostics(code);
  }

  Future<void> test_autofillHint_doesNotReport() async {
    await assertNoDiagnostics(_source('TestWidget(null, autofillHints: const [AutofillHints.oneTimeCode]);'));
  }

  Future<void> test_nonWidgetStringInsideCallback_reports() async {
    final code = _source("TestWidget(null, builder: () { const label = 'Hello'; return TestWidget(null); });");
    await assertDiagnostics(code, [lint(code.indexOf("'Hello'"), 7)]);
  }

  Future<void> test_constantReferenceInsideCallback_reports() async {
    final code = _source("TestWidget(null, builder: () { const label = 'Hello'; return TestWidget(label); });");
    await assertDiagnostics(code, [lint(code.indexOf("'Hello'"), 7)]);
  }

  Future<void> test_widgetInsideCallback_reports() async {
    final code = _source("TestWidget(null, builder: () => TestWidget('Hello'));");
    await assertDiagnostics(code, [lint(code.indexOf("'Hello'"), 7)]);
  }

  Future<void> test_customWidgetExtendingWidget_reports() async {
    final code = _customWidgetSource('extends', "CustomWidget('Hello');");
    await assertDiagnostics(code, [lint(code.indexOf("'Hello'"), 7)]);
  }

  Future<void> test_customWidgetImplementingWidget_reports() async {
    final code = _customWidgetSource('implements', "CustomWidget('Hello');");
    await assertDiagnostics(code, [lint(code.indexOf("'Hello'"), 7)]);
  }

  Future<void> test_userDefinedWidget_reports() async {
    final code = r'''
      class Widget {}
      class CustomWidget extends Widget {
        CustomWidget(String label);
      }

      void build() {
        CustomWidget('Hello');
      }
''';
    await assertDiagnostics(code, [lint(code.indexOf("'Hello'"), 7)]);
  }

  Future<void> test_technicalIdentifier_reports() async {
    final code = _source("TestWidget('assets/logo.png', label: 'login-button');");
    await assertDiagnostics(code, [
      lint(code.indexOf("'assets/logo.png'"), 17),
      lint(code.indexOf("'login-button'"), 14),
    ]);
  }

  Future<void> test_ignoredDiagnostic_doesNotReport() async {
    await assertNoDiagnostics(
      _source('''
      // ignore: avoid_hardcoded_strings_in_widgets
      TestWidget('Hello');
'''),
    );
  }

  String _source(String statement, {String parameters = ''}) =>
      '''
      import 'package:flutter/widgets.dart';

      void build($parameters) {
        $statement
      }
''';

  String _customWidgetSource(String relationship, String statement) =>
      '''
      import 'package:flutter/widgets.dart';

      class CustomWidget $relationship Widget {
        CustomWidget(String label);
      }

      void build() {
        $statement
      }
''';
}
