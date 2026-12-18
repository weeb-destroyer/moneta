// ignore_for_file: non_constant_identifier_names

import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:app_lints/src/prefer_barrel_imports_lint.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

/// Runs the reflective tests for [PreferBarrelImportsTest].
void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(PreferBarrelImportsTest);
    defineReflectiveTests(PreferBarrelImportsSameFolderTest);
  });
}

/// Tests the barrel import preference rule.
@reflectiveTest
final class PreferBarrelImportsTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = PreferBarrelImports();
    super.setUp();
  }

  /// Reports a direct import when the folder barrel exports its target.
  Future<void> test_exportedFile_reports() async {
    newFile('$testPackageLibPath/layout/layout.dart', "export 'theme.dart';");
    newFile('$testPackageLibPath/layout/theme.dart', 'class AppTheme {}');
    const code = "import 'layout/theme.dart';\nAppTheme? theme;";

    await assertDiagnostics(code, [
      lint(code.indexOf("'layout/theme.dart'"), "'layout/theme.dart'".length, correctionContains: 'layout/layout.dart'),
    ]);
  }

  /// Allows importing the barrel itself.
  Future<void> test_barrelImport_doesNotReport() async {
    newFile('$testPackageLibPath/layout/layout.dart', "export 'theme.dart';");
    newFile('$testPackageLibPath/layout/theme.dart', 'class AppTheme {}');

    await assertNoDiagnostics("import 'layout/layout.dart';\nAppTheme? theme;");
  }

  /// Allows a direct import when the barrel does not export the target.
  Future<void> test_notExported_doesNotReport() async {
    newFile('$testPackageLibPath/layout/layout.dart', "export 'spacing.dart';");
    newFile('$testPackageLibPath/layout/theme.dart', 'class AppTheme {}');
    newFile('$testPackageLibPath/layout/spacing.dart', 'class Spacing {}');

    await assertNoDiagnostics("import 'layout/theme.dart';\nAppTheme? theme;");
  }
}

/// Tests imports originating inside a folder that owns a barrel.
@reflectiveTest
final class PreferBarrelImportsSameFolderTest extends AnalysisRuleTest {
  @override
  String get testFileName => 'layout/spacing.dart';

  @override
  void setUp() {
    rule = PreferBarrelImports();
    super.setUp();
  }

  /// Allows direct imports made from within the barrel's folder.
  Future<void> test_directImport_doesNotReport() async {
    newFile('$testPackageLibPath/layout/layout.dart', "export 'theme.dart';\nexport 'spacing.dart';");
    newFile('$testPackageLibPath/layout/theme.dart', 'class AppTheme {}');

    await assertNoDiagnostics("import 'theme.dart';\nAppTheme? theme;");
  }

  /// Reports a barrel import made from within the barrel's folder.
  Future<void> test_barrelImport_reports() async {
    newFile('$testPackageLibPath/layout/layout.dart', "export 'theme.dart';");
    newFile('$testPackageLibPath/layout/theme.dart', 'class AppTheme {}');
    const code = "import 'layout.dart';\nAppTheme? theme;";

    await assertDiagnostics(code, [
      lint(code.indexOf("'layout.dart'"), "'layout.dart'".length, correctionContains: 'required files'),
    ]);
  }
}
