// ignore_for_file: non_constant_identifier_names

import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:app_lints/src/require_repository_extends_base_lint.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

/// Runs the reflective tests for repository inheritance rules.
void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(RequireRepositoryExtendsBaseTest);
    defineReflectiveTests(RequireRepositoryExtendsBaseFolderTest);
    defineReflectiveTests(RequireRepositoryExtendsBaseOutsideEntitiesTest);
    defineReflectiveTests(RequireRepositoryExtendsBaseFileTest);
  });
}

/// Tests repository contracts declared outside the entities base folder.
@reflectiveTest
final class RequireRepositoryExtendsBaseTest extends AnalysisRuleTest {
  @override
  String get testPackageRootPath => '$workspaceRootPath/domain';

  @override
  String get testFileName => 'src/entities/order/order_repository.dart';

  @override
  void setUp() {
    rule = RequireRepositoryExtendsBase();
    newPackage('domain').addFile('lib/src/entities/base/base_repository.dart', r'''
      abstract class BaseRepository<F> {}
    ''');
    super.setUp();
  }

  /// Allows a repository that directly inherits the domain base repository.
  Future<void> test_directInheritance_doesNotReport() async {
    await assertNoDiagnostics(r'''
      import 'package:domain/src/entities/base/base_repository.dart';

      abstract class OrderRepository extends BaseRepository<String> {}
    ''');
  }

  /// Allows a repository that indirectly inherits the domain base repository.
  Future<void> test_indirectInheritance_doesNotReport() async {
    await assertNoDiagnostics(r'''
      import 'package:domain/src/entities/base/base_repository.dart';

      abstract class FeatureRepositoryBase extends BaseRepository<String> {}
      abstract class OrderRepository extends FeatureRepositoryBase {}
    ''');
  }

  /// Reports a repository contract that does not inherit the required base.
  Future<void> test_missingInheritance_reports() async {
    const code = 'abstract class OrderRepository {}';

    await assertDiagnostics(code, [lint(code.indexOf('OrderRepository'), 'OrderRepository'.length)]);
  }

  /// Allows domain entity classes whose names do not identify repositories.
  Future<void> test_nonRepository_doesNotReport() async {
    await assertNoDiagnostics('class Order {}');
  }
}

/// Tests the repository inheritance exemption for reusable base contracts.
@reflectiveTest
final class RequireRepositoryExtendsBaseFolderTest extends AnalysisRuleTest {
  @override
  String get testPackageRootPath => '$workspaceRootPath/domain';

  @override
  String get testFileName => 'src/entities/base/contracts/crud_repository.dart';

  @override
  void setUp() {
    rule = RequireRepositoryExtendsBase();
    super.setUp();
  }

  /// Allows repository declarations anywhere below the entities base folder.
  Future<void> test_baseRepository_doesNotReport() async {
    await assertNoDiagnostics('abstract class CrudRepository {}');
  }
}

/// Tests files outside the domain entities layer.
@reflectiveTest
final class RequireRepositoryExtendsBaseOutsideEntitiesTest extends AnalysisRuleTest {
  @override
  String get testPackageRootPath => '$workspaceRootPath/domain';

  @override
  String get testFileName => 'src/use_cases/order/order_repository.dart';

  @override
  void setUp() {
    rule = RequireRepositoryExtendsBase();
    super.setUp();
  }

  /// Allows repository-shaped declarations outside the entities layer.
  Future<void> test_outsideEntities_doesNotReport() async {
    await assertNoDiagnostics('abstract class OrderRepository {}');
  }
}

/// Tests repository-shaped declarations in excluded test files.
@reflectiveTest
final class RequireRepositoryExtendsBaseFileTest extends AnalysisRuleTest {
  @override
  String get testPackageRootPath => '$workspaceRootPath/domain';

  @override
  String get testFileName => 'src/entities/order/order_repository_test.dart';

  @override
  void setUp() {
    rule = RequireRepositoryExtendsBase();
    super.setUp();
  }

  /// Allows repository test doubles without the production inheritance rule.
  Future<void> test_testFile_doesNotReport() async {
    await assertNoDiagnostics('abstract class OrderRepository {}');
  }
}
