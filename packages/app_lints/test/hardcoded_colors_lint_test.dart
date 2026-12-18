// ignore_for_file: non_constant_identifier_names

import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:app_lints/src/hardcoded_colors_lint.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidUsingHardcodedColorsTest);
  });
}

@reflectiveTest
class AvoidUsingHardcodedColorsTest extends AnalysisRuleTest {
  @override
  bool get addFlutterPackageDep => true;

  @override
  void setUp() {
    rule = AvoidUsingHardcodedColors();
    super.setUp();
  }

  Future<void> test_literalColor_reports() async {
    final code = _uiSource('final color = Color(0xFF112233);');
    final expression = 'Color(0xFF112233)';

    await assertDiagnostics(code, [
      lint(code.indexOf(expression), expression.length, correctionContains: 'theme-derived color'),
    ]);
  }

  Future<void> test_colorFromVariable_reports() async {
    final code = _uiSource('''
      const value = 0xFF112233;
      final color = Color(value);
''');
    final expression = 'Color(value)';

    await assertDiagnostics(code, [lint(code.indexOf(expression), expression.length)]);
  }

  Future<void> test_constColorDeclaration_reports() async {
    final code = _uiSource('const color = Color(0xFF112233);');
    final expression = 'Color(0xFF112233)';

    await assertDiagnostics(code, [lint(code.indexOf(expression), expression.length)]);
  }

  Future<void> test_fromArgb_reports() async {
    final code = _uiSource('final color = Color.fromARGB(255, 1, 2, 3);');
    final expression = 'Color.fromARGB(255, 1, 2, 3)';

    await assertDiagnostics(code, [lint(code.indexOf(expression), expression.length)]);
  }

  Future<void> test_fromRgba_reports() async {
    final code = _uiSource('final color = Color.fromRGBO(1, 2, 3, 0.5);');
    final expression = 'Color.fromRGBO(1, 2, 3, 0.5)';

    await assertDiagnostics(code, [lint(code.indexOf(expression), expression.length)]);
  }

  Future<void> test_prefixedColor_reports() async {
    final code = r'''
      import 'dart:ui' as ui;

      void build() {
        final color = ui.Color(0xFF112233);
      }
''';
    final expression = 'ui.Color(0xFF112233)';

    await assertDiagnostics(code, [lint(code.indexOf(expression), expression.length)]);
  }

  Future<void> test_userDefinedColor_doesNotReport() async {
    await assertNoDiagnostics(r'''
      class Color {
        Color(int value);
      }

      void build() {
        final color = Color(123);
      }
''');
  }

  Future<void> test_themeDerivedColor_doesNotReport() async {
    await assertNoDiagnostics(r'''
      import 'dart:ui';

      abstract class AppTheme {
        Color get primary;
      }

      void build(AppTheme theme) {
        final color = theme.primary;
      }
''');
  }

  Future<void> test_staticProducerWithoutDirectConstruction_doesNotReport() async {
    await assertNoDiagnostics(r'''
      import 'dart:ui';

      abstract class AppTheme {
        Color get primary;
        Color get secondary;
      }

      abstract final class ColorTools {
        static Color blend(Color first, Color second) => first;
      }

      void build(AppTheme theme) {
        final color = ColorTools.blend(theme.primary, theme.secondary);
      }
''');
  }

  Future<void> test_producerWithNestedDirectColor_reports() async {
    final code = _uiSource('''
      Color blend(Color first, Color second) => first;
      final color = blend(themeColor, Color(0xFF112233));
''', parameters: 'Color themeColor');
    final expression = 'Color(0xFF112233)';

    await assertDiagnostics(code, [lint(code.indexOf(expression), expression.length)]);
  }

  Future<void> test_ignoredDiagnostic_doesNotReport() async {
    await assertNoDiagnostics(
      _uiSource('''
      // ignore: avoid_using_hardcoded_colors
      final color = Color(0xFF112233);
'''),
    );
  }

  String _uiSource(String body, {String parameters = ''}) =>
      '''
      import 'dart:ui';

      void build($parameters) {
        $body
      }
''';
}
