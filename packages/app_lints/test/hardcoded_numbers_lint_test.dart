// ignore_for_file: non_constant_identifier_names

import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:app_lints/src/hardcoded_numbers_lint.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidUsingHardcodedNumbersInWidgetsTest);
  });
}

@reflectiveTest
class AvoidUsingHardcodedNumbersInWidgetsTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidUsingHardcodedNumbersInWidgets();
    newPackage('flutter').addFile('lib/widgets.dart', "export 'src/widgets/framework.dart';");
    newPackage('flutter').addFile('lib/src/widgets/framework.dart', r'''
      abstract class Widget {}

      class TestWidget extends Widget {
        TestWidget(Object? value, {Object? width, Object? values, Widget Function()? builder});
      }
''');
    super.setUp();
  }

  Future<void> test_integerNamedArgument_reports() async {
    final code = _source('TestWidget(null, width: 8);');
    await assertDiagnostics(code, [lint(code.indexOf('8'), 1)]);
  }

  Future<void> test_doublePositionalArgument_reports() async {
    final code = _source('TestWidget(1.5);');
    await assertDiagnostics(code, [lint(code.indexOf('1.5'), 3)]);
  }

  Future<void> test_negativeNumber_reportsLiteral() async {
    final code = _source('TestWidget(null, width: -8);');
    await assertDiagnostics(code, [lint(code.indexOf('8'), 1)]);
  }

  Future<void> test_binaryExpression_reportsBothNumbers() async {
    final code = _source('TestWidget(null, width: 8 + 4);');
    await assertDiagnostics(code, [lint(code.indexOf('8'), 1), lint(code.indexOf('4'), 1)]);
  }

  Future<void> test_collectionArgument_reportsEveryNumber() async {
    final code = _source('TestWidget(null, values: <int>[2, 3, 4]);');
    await assertDiagnostics(code, [lint(code.indexOf('2'), 1), lint(code.indexOf('3'), 1), lint(code.indexOf('4'), 1)]);
  }

  Future<void> test_nestedValueObject_reports() async {
    final code = _source('TestWidget(Duration(milliseconds: 300));');
    await assertDiagnostics(code, [lint(code.indexOf('300'), 3)]);
  }

  Future<void> test_scientificNotation_reports() async {
    final code = _source('TestWidget(1e3);');
    await assertDiagnostics(code, [lint(code.indexOf('1e3'), 3)]);
  }

  Future<void> test_widgetInsideCallback_reports() async {
    final code = _source('TestWidget(null, builder: () => TestWidget(12));');
    await assertDiagnostics(code, [lint(code.indexOf('12'), 2)]);
  }

  Future<void> test_nonWidgetNumberInsideCallback_doesNotReport() async {
    await assertNoDiagnostics(
      _source('TestWidget(null, builder: () { final value = 12; return TestWidget(value); });'),
    );
  }

  Future<void> test_constantReference_doesNotReport() async {
    await assertNoDiagnostics('''
      import 'package:flutter/widgets.dart';

      const spacing = 8;

      void build() {
        TestWidget(null, width: spacing);
      }
''');
  }

  Future<void> test_hexLiteral_doesNotReport() async {
    await assertNoDiagnostics(_source('TestWidget(0xFF00FF);'));
  }

  Future<void> test_allowedCommonIntegers_doesNotReport() async {
    await assertNoDiagnostics(_source('TestWidget(0, width: 1, values: <int>[-1, 0, 1]);'));
  }

  Future<void> test_zeroDouble_stillReports() async {
    final code = _source('TestWidget(0.0);');
    await assertDiagnostics(code, [lint(code.indexOf('0.0'), 3)]);
  }

  Future<void> test_collectionForAndIf_doesNotReport() async {
    await assertNoDiagnostics(
      _source('''
        final items = <int>[10, 20, 30];
        TestWidget(null, values: <Object>[
          for (var i = 0; i < items.length; i++)
            if (i > 2) items[i],
        ]);
      '''),
    );
  }

  Future<void> test_comparisonAndTernaryCondition_doesNotReport() async {
    await assertNoDiagnostics(
      _source('''
        final count = 3;
        TestWidget(count == 2 ? 'two' : 'other');
      '''),
    );
  }

  Future<void> test_nonWidgetConstructor_doesNotReport() async {
    await assertNoDiagnostics(r'''
      class Size {
        Size(this.width);
        final int width;
      }

      void build() {
        Size(8);
      }
''');
  }

  Future<void> test_customWidget_reports() async {
    final code = '''
      import 'package:flutter/widgets.dart';

      class CustomWidget extends Widget {
        CustomWidget({Object? width});
      }

      void build() {
        CustomWidget(width: 8);
      }
''';
    await assertDiagnostics(code, [lint(code.lastIndexOf('8'), 1)]);
  }

  Future<void> test_userDefinedWidget_doesNotReport() async {
    await assertNoDiagnostics(r'''
      class Widget {}

      class CustomWidget extends Widget {
        CustomWidget({Object? width});
      }

      void build() {
        CustomWidget(width: 8);
      }
''');
  }

  Future<void> test_ignoredDiagnostic_doesNotReport() async {
    await assertNoDiagnostics(
      _source('''
      // ignore: avoid_using_hardcoded_numbers
      TestWidget(null, width: 8);
'''),
    );
  }

  String _source(String statement) =>
      '''
      import 'package:flutter/widgets.dart';

      void build() {
        $statement
      }
''';
}
