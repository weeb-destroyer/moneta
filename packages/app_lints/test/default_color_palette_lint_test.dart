// ignore_for_file: non_constant_identifier_names

import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:app_lints/src/default_color_palette_lint.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidUsingDefaultColorPaletteTest);
  });
}

@reflectiveTest
class AvoidUsingDefaultColorPaletteTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidUsingDefaultColorPalette();
    newPackage('flutter').addFile('lib/material.dart', "export 'src/material/colors.dart';");
    newPackage('flutter').addFile('lib/cupertino.dart', "export 'src/cupertino/colors.dart';");
    newPackage('flutter').addFile('lib/src/material/colors.dart', r'''
      abstract final class Colors {
        static const red = 0;
        static const blue = 1;
      }
''');
    newPackage('flutter').addFile('lib/src/cupertino/colors.dart', r'''
      abstract final class CupertinoColors {
        static const activeBlue = 0;
        static const systemRed = 1;
      }
''');
    super.setUp();
  }

  Future<void> test_paletteColor_reportsDiagnostic() async {
    final code = _source('final color = Colors.red;');

    await assertDiagnostics(code, [lint(code.indexOf('Colors'), 'Colors'.length, correctionContains: 'Theme.of')]);
  }

  Future<void> test_prefixedPaletteColor_reportsDiagnostic() async {
    final code = r'''
      import 'package:flutter/material.dart' as material;

      void build() {
        final color = material.Colors.red;
      }
''';

    await assertDiagnostics(code, [lint(code.indexOf('Colors'), 'Colors'.length)]);
  }

  Future<void> test_multiplePaletteColors_reportEachDiagnostic() async {
    final code = _source('''
      final primary = Colors.red;
      final secondary = Colors.blue;
''');
    final firstOffset = code.indexOf('Colors');
    final secondOffset = code.indexOf('Colors', firstOffset + 1);

    await assertDiagnostics(code, [lint(firstOffset, 'Colors'.length), lint(secondOffset, 'Colors'.length)]);
  }

  Future<void> test_appPalette_doesNotReport() async {
    await assertNoDiagnostics(r'''
      abstract final class AppColors {
        static const red = 0;
      }

      void build() {
        final color = AppColors.red;
      }
''');
  }

  Future<void> test_userDefinedColors_doesNotReport() async {
    await assertNoDiagnostics(r'''
      abstract final class Colors {
        static const red = 0;
      }

      void build() {
        final color = Colors.red;
      }
''');
  }

  Future<void> test_localVariableNamedColors_doesNotReport() async {
    await assertNoDiagnostics(r'''
      void build() {
        const Colors = 1;
        final color = Colors;
      }
''');
  }

  Future<void> test_userDefinedCupertinoColors_doesNotReport() async {
    await assertNoDiagnostics(r'''
      abstract final class CupertinoColors {
        static const activeBlue = 0;
      }

      void build() {
        final color = CupertinoColors.activeBlue;
      }
''');
  }

  Future<void> test_barePaletteReference_reportsDiagnostic() async {
    final code = _source('final palette = Colors;');

    await assertDiagnostics(code, [lint(code.indexOf('Colors'), 'Colors'.length)]);
  }

  Future<void> test_cupertinoColor_reportsDiagnostic() async {
    final code = r'''
      import 'package:flutter/cupertino.dart';

      void build() {
        final color = CupertinoColors.activeBlue;
      }
''';

    await assertDiagnostics(code, [lint(code.indexOf('CupertinoColors'), 'CupertinoColors'.length)]);
  }

  Future<void> test_prefixedCupertinoColor_reportsDiagnostic() async {
    final code = r'''
      import 'package:flutter/cupertino.dart' as cupertino;

      void build() {
        final color = cupertino.CupertinoColors.systemRed;
      }
''';

    await assertDiagnostics(code, [lint(code.indexOf('CupertinoColors'), 'CupertinoColors'.length)]);
  }

  Future<void> test_paletteColorsInNestedExpressions_reportDiagnostics() async {
    final code = _source('''
      bool condition() => throw 0;
      final colors = <int>[Colors.red, condition() ? Colors.blue : Colors.red];
''');
    final firstOffset = code.indexOf('Colors');
    final secondOffset = code.indexOf('Colors', firstOffset + 1);
    final thirdOffset = code.indexOf('Colors', secondOffset + 1);

    await assertDiagnostics(code, [
      lint(firstOffset, 'Colors'.length),
      lint(secondOffset, 'Colors'.length),
      lint(thirdOffset, 'Colors'.length),
    ]);
  }

  Future<void> test_lowercaseColors_doesNotReport() async {
    await assertNoDiagnostics(r'''
      void build() {
        const colors = 1;
        final color = colors;
      }
''');
  }

  Future<void> test_ignoredDiagnostic_doesNotReport() async {
    await assertNoDiagnostics(
      _source('''
      // ignore: avoid_using_default_color_palette
      final color = Colors.red;
'''),
    );
  }

  Future<void> test_colorsInCommentAndString_doNotReport() async {
    await assertNoDiagnostics(r'''
      void build() {
        // Colors.red is mentioned only as documentation.
        const description = 'Colors.blue';
      }
''');
  }

  String _source(String body) =>
      '''
      import 'package:flutter/material.dart';

      void build() {
        $body
      }
''';
}
