// ignore_for_file: non_constant_identifier_names

import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:app_lints/src/avoid_use_case_dependencies_in_entities_lint.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

/// Runs the reflective tests for domain dependency direction rules.
void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidUseCaseDependenciesInEntitiesTest);
    defineReflectiveTests(AvoidUseCaseDependenciesOutsideEntitiesTest);
  });
}

/// Tests imports and exports originating in domain entities.
@reflectiveTest
final class AvoidUseCaseDependenciesInEntitiesTest extends AnalysisRuleTest {
  @override
  String get testPackageRootPath => '$workspaceRootPath/domain';

  @override
  String get testFileName => 'src/entities/order/order.dart';

  @override
  void setUp() {
    rule = AvoidUseCaseDependenciesInEntities();
    newFile('$testPackageLibPath/src/use_cases/order/load_order_use_case.dart', 'class LoadOrderUseCase {}');
    newFile('$testPackageLibPath/src/entities/base/base_failure.dart', 'class BaseFailure {}');
    super.setUp();
  }

  /// Reports a relative import from entities to use cases.
  Future<void> test_relativeUseCaseImport_reports() async {
    const code = '''
import '../../use_cases/order/load_order_use_case.dart';

LoadOrderUseCase? useCase;
''';

    await assertDiagnostics(code, [
      lint(code.indexOf("'../../"), "'../../use_cases/order/load_order_use_case.dart'".length),
    ]);
  }

  /// Reports a package import from entities to use cases.
  Future<void> test_packageUseCaseImport_reports() async {
    const code = '''
import 'package:test/src/use_cases/order/load_order_use_case.dart';

LoadOrderUseCase? useCase;
''';

    await assertDiagnostics(code, [
      lint(code.indexOf("'package:"), "'package:test/src/use_cases/order/load_order_use_case.dart'".length),
    ]);
  }

  /// Reports a relative export from entities to use cases.
  Future<void> test_relativeUseCaseExport_reports() async {
    const code = "export '../../use_cases/order/load_order_use_case.dart';";

    await assertDiagnostics(code, [
      lint(code.indexOf("'../../"), "'../../use_cases/order/load_order_use_case.dart'".length),
    ]);
  }

  /// Allows dependencies that remain inside the entities layer.
  Future<void> test_entityImport_doesNotReport() async {
    await assertNoDiagnostics('''
import '../base/base_failure.dart';

BaseFailure? failure;
''');
  }
}

/// Tests use-case imports originating outside domain entities.
@reflectiveTest
final class AvoidUseCaseDependenciesOutsideEntitiesTest extends AnalysisRuleTest {
  @override
  String get testPackageRootPath => '$workspaceRootPath/domain';

  @override
  String get testFileName => 'src/domain.dart';

  @override
  void setUp() {
    rule = AvoidUseCaseDependenciesInEntities();
    newFile('$testPackageLibPath/src/use_cases/order/load_order_use_case.dart', 'class LoadOrderUseCase {}');
    super.setUp();
  }

  /// Allows a use-case import from outside the entities layer.
  Future<void> test_outsideEntities_doesNotReport() async {
    await assertNoDiagnostics('''
import 'use_cases/order/load_order_use_case.dart';

LoadOrderUseCase? useCase;
''');
  }
}
